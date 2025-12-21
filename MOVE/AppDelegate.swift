import Cocoa
import ApplicationServices
import ServiceManagement

@main
class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var isSystemShuttingDown = false
    
    private var isLikelyLoginItemLaunch: Bool {
        var boottime = timeval()
        var size = MemoryLayout<timeval>.size
        var mib: [Int32] = [CTL_KERN, KERN_BOOTTIME]
        
        if sysctl(&mib, 2, &boottime, &size, nil, 0) == 0 {
            let bootDate = Date(timeIntervalSince1970: TimeInterval(boottime.tv_sec))
            let timeSinceBoot = Date().timeIntervalSince(bootDate)
            return timeSinceBoot < 120
        }
        return false
    }
    
    func applicationWillFinishLaunching(_ notification: Notification) {
        UserDefaults.standard.set(false, forKey: "NSQuitAlwaysKeepsWindows")
        UserDefaults.standard.synchronize()
        
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(systemWillPowerOff(_:)),
            name: NSWorkspace.willPowerOffNotification,
            object: nil
        )
    }
    
    @objc private func systemWillPowerOff(_ notification: Notification) {
        isSystemShuttingDown = true
    }
    
    func applicationDidFinishLaunching(_ aNotification: Notification) {
        if ProcessInfo.processInfo.arguments.contains("--clear-user-defaults") {
            UserDefaults.standard.removeObject(forKey: "SavedLayouts")
            UserDefaults.standard.synchronize()
            let emptyArray: [[String: Any]] = []
            if let emptyData = try? JSONSerialization.data(withJSONObject: emptyArray) {
                UserDefaults.standard.set(emptyData, forKey: "SavedLayouts")
            }
            UserDefaults.standard.synchronize()
        }
        
        DispatchQueue.main.async {
            for window in NSApplication.shared.windows {
                window.restorationClass = nil
                window.isRestorable = false
                window.delegate = self
            }
        }
        
        let shouldStartMinimized = BackgroundModeManager.shared.startOnLogin && isLikelyLoginItemLaunch
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            if let window = NSApplication.shared.windows.first {
                window.restorationClass = nil
                window.isRestorable = false
                window.delegate = self
                
                if shouldStartMinimized {
                    window.orderOut(nil)
                    BackgroundModeManager.shared.setMainWindowVisible(false)
                } else {
                    window.makeKeyAndOrderFront(nil)
                    NSApp.activate(ignoringOtherApps: true)
                }
            }
            self.setupWindowMenu()
        }
    }
    

    func applicationWillTerminate(_ aNotification: Notification) {
    }
    
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        if isSystemShuttingDown {
            return performTermination()
        }
        
        let mainWindow = NSApplication.shared.windows.first { $0.className.contains("Window") && !$0.className.contains("Panel") }
        let hasVisibleMainWindow = mainWindow?.isVisible == true
        
        if !hasVisibleMainWindow && BackgroundModeManager.shared.currentMode == .menuBar {
            return performTermination()
        }
        
        let alert = NSAlert()
        alert.messageText = "Quit MOVE?"
        alert.informativeText = "Would you like to quit MOVE or minimize it to the dock/menu bar?"
        alert.alertStyle = .informational
        
        alert.addButton(withTitle: "Quit")
        alert.addButton(withTitle: "Minimize")
        alert.addButton(withTitle: "Cancel")
        
        let response = alert.runModal()
        
        switch response {
        case .alertFirstButtonReturn:
            return performTermination()
        case .alertSecondButtonReturn:
            if let window = mainWindow {
                window.orderOut(nil)
            }
            BackgroundModeManager.shared.setMainWindowVisible(false)
            return .terminateCancel
        default:
            return .terminateCancel
        }
    }
    
    private func performTermination() -> NSApplication.TerminateReply {
        NSApp.stopModal()
        NSApp.abortModal()
        
        HotkeyManager.shared.unregisterAll()
        
        for window in NSApplication.shared.windows {
            if let sheet = window.attachedSheet {
                window.endSheet(sheet, returnCode: .cancel)
            }
            window.orderOut(nil)
        }
        
        return .terminateNow
    }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        return false
    }
    
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            if let window = NSApplication.shared.windows.first {
                window.makeKeyAndOrderFront(nil)
                NSApp.activate(ignoringOtherApps: true)
                BackgroundModeManager.shared.setMainWindowVisible(true)
            }
        }
        return true
    }
    
    func applicationDidBecomeActive(_ notification: Notification) {
        if let window = NSApplication.shared.windows.first, !window.isVisible {
            window.makeKeyAndOrderFront(nil)
            BackgroundModeManager.shared.setMainWindowVisible(true)
        }
    }
    
    private func setupWindowMenu() {
        guard let windowMenu = NSApp.mainMenu?.item(withTitle: "Window")?.submenu else {
            return
        }
        
        let existingItem = windowMenu.items.first { $0.action == #selector(showMainWindow) }
        if existingItem != nil {
            return
        }
        
        var insertIndex = windowMenu.numberOfItems
        if let bringAllIndex = windowMenu.items.firstIndex(where: { $0.title == "Bring All to Front" }) {
            insertIndex = bringAllIndex + 1
        }
        
        if insertIndex < windowMenu.numberOfItems {
            let itemAtInsert = windowMenu.items[insertIndex]
            if !itemAtInsert.isSeparatorItem {
                windowMenu.insertItem(NSMenuItem.separator(), at: insertIndex)
                insertIndex += 1
            }
        } else {
            windowMenu.addItem(NSMenuItem.separator())
            insertIndex = windowMenu.numberOfItems
        }
        
        let showWindowItem = NSMenuItem(title: "MOVE", action: #selector(showMainWindow), keyEquivalent: "")
        showWindowItem.target = self
        windowMenu.insertItem(showWindowItem, at: insertIndex)
    }
    
    @objc private func showMainWindow() {
        if let window = NSApplication.shared.windows.first {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}

