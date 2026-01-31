import Cocoa
import ApplicationServices
import ServiceManagement

@main
class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var isSystemShuttingDown = false
    private var mainWindowController: NSWindowController?
    
    func applicationWillFinishLaunching(_ notification: Notification) {
        UserDefaults.standard.set(false, forKey: "NSQuitAlwaysKeepsWindows")
        UserDefaults.standard.synchronize()
        
        // Use the user's preference to determine startup behavior.
        // If they've enabled "Start on Login", they want the app to start hidden.
        // This is reliable - no need to detect launch method.
        let startOnLoginEnabled = UserDefaults.standard.bool(forKey: "StartOnLogin")
        if startOnLoginEnabled {
            NSApp.setActivationPolicy(.accessory)
        }
        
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
        // Clear user defaults only in UI test environment (prevents accidental data loss)
        if ProcessInfo.processInfo.arguments.contains("--clear-user-defaults") &&
           ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil {
            UserDefaults.standard.removeObject(forKey: "SavedLayouts")
            UserDefaults.standard.synchronize()
        }
        
        // Register hotkeys FIRST - this must work even when window is hidden
        registerAllHotkeysFromPersistence()
        
        // No initialViewController in storyboard - window does NOT exist yet.
        // We create it only when we want to show it.
        
        // Use the user's preference to determine startup behavior.
        // If "Start on Login" is enabled, user wants app to start hidden.
        let startOnLoginEnabled = UserDefaults.standard.bool(forKey: "StartOnLogin")
        if startOnLoginEnabled {
            // Start hidden: don't create window at all
            BackgroundModeManager.shared.setMainWindowVisible(false)
        } else {
            // Normal launch: create and show the window
            NSApp.setActivationPolicy(.regular)
            showMainWindowInternal()
        }
        
        setupWindowMenu()
    }
    
    /// Register all hotkeys from saved layouts - works without ViewController
    private func registerAllHotkeysFromPersistence() {
        let layouts = LayoutPersistence.loadSavedLayouts()
        HotkeyManager.shared.unregisterAll()
        
        for (index, layout) in layouts.enumerated() {
            guard let hotkey = layout.hotkey else { continue }
            
            HotkeyManager.shared.registerHotkey(hotkey, forLayoutIndex: index) {
                // Apply layout without showing MOVE window
                WindowRestore.restoreLayout(layout)
            }
        }
    }
    
    /// Show the main window - creates it from storyboard if needed
    private func showMainWindowInternal() {
        // Check if window already exists
        if let existingWindow = mainWindowController?.window, existingWindow.isVisible {
            existingWindow.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }
        
        // Create window from storyboard
        let storyboard = NSStoryboard(name: "Main", bundle: nil)
        if let windowController = storyboard.instantiateController(withIdentifier: "MainWindowController") as? NSWindowController {
            mainWindowController = windowController
            windowController.window?.restorationClass = nil
            windowController.window?.isRestorable = false
            windowController.window?.delegate = self
            windowController.showWindow(nil)
            NSApp.activate(ignoringOtherApps: true)
            BackgroundModeManager.shared.setMainWindowVisible(true)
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
        // This is called when user explicitly clicks the app icon (dock, Finder, etc.)
        // ALWAYS show window on explicit user action - this is required behavior
        if !flag {
            NSApp.setActivationPolicy(.regular)
            showMainWindowInternal()
        }
        return true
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
        NSApp.setActivationPolicy(.regular)
        showMainWindowInternal()
    }
}

