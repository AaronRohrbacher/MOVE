import Cocoa

class HotkeyManager {
    static let shared = HotkeyManager()
    
    private var globalMonitor: Any?
    private var localMonitor: Any?
    private var hotkeyHandlers: [String: () -> Void] = [:]
    private var layoutIndices: [String: Int] = [:] // Track which layout index uses which hotkey

    private init() {}

    static func normalizeModifiers(_ modifiers: NSEvent.ModifierFlags) -> UInt {
        return modifiers.rawValue & (NSEvent.ModifierFlags.command.rawValue |
                                   NSEvent.ModifierFlags.shift.rawValue |
                                   NSEvent.ModifierFlags.option.rawValue |
                                   NSEvent.ModifierFlags.control.rawValue)
    }
    
    func registerHotkey(_ hotkey: HotkeyData, forLayoutIndex index: Int, handler: @escaping () -> Void) {
        let key = hotkeyKey(hotkey)

        if let existingKey = layoutIndices.first(where: { $0.value == index })?.key {
            hotkeyHandlers.removeValue(forKey: existingKey)
            layoutIndices.removeValue(forKey: existingKey)
        }

        hotkeyHandlers[key] = handler
        layoutIndices[key] = index
        startMonitoring()
    }
    
    func unregisterHotkey(_ hotkey: HotkeyData) {
        let key = hotkeyKey(hotkey)
        hotkeyHandlers.removeValue(forKey: key)
        layoutIndices.removeValue(forKey: key)
        if hotkeyHandlers.isEmpty {
            stopMonitoring()
        }
    }
    
    func unregisterHotkeyForLayout(at index: Int) {
        if let existingKey = layoutIndices.first(where: { $0.value == index })?.key {
            hotkeyHandlers.removeValue(forKey: existingKey)
            layoutIndices.removeValue(forKey: existingKey)
            if hotkeyHandlers.isEmpty {
                stopMonitoring()
            }
        }
    }
    
    func unregisterAll() {
        hotkeyHandlers.removeAll()
        layoutIndices.removeAll()
        stopMonitoring()
    }
    
    private func hotkeyKey(_ hotkey: HotkeyData) -> String {
        return "\(hotkey.keyCode)_\(hotkey.modifiers)"
    }
    
    private func startMonitoring() {
        guard globalMonitor == nil && localMonitor == nil else { return }

        let hasAccessibility = AXIsProcessTrustedWithOptions([kAXTrustedCheckOptionPrompt.takeRetainedValue() as String: false] as CFDictionary)

        if hasAccessibility {
            globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.keyDown, .flagsChanged]) { [weak self] event in
                self?.handleEvent(event)
            }
        }

        localMonitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .flagsChanged]) { [weak self] event in
            self?.handleEvent(event)
            return event
        }
    }

    private func stopMonitoring() {
        if let monitor = globalMonitor {
            NSEvent.removeMonitor(monitor)
            globalMonitor = nil
        }
        if let monitor = localMonitor {
            NSEvent.removeMonitor(monitor)
            localMonitor = nil
        }
    }
    
    private func handleEvent(_ event: NSEvent) {
        let keyCode = event.keyCode
        let modifiers = event.modifierFlags.intersection([.command, .shift, .option, .control])
        let normalizedModifiers = HotkeyManager.normalizeModifiers(modifiers)

        let key = "\(keyCode)_\(normalizedModifiers)"

        if event.type == .keyDown {
            if let handler = hotkeyHandlers[key] {
                DispatchQueue.main.async {
                    handler()
                }
            }
        }
    }
    
    deinit {
        stopMonitoring()
    }
}

