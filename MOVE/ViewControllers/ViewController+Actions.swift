import ApplicationServices
import Cocoa

extension ViewController {
    @objc func hotkeyButtonClicked(_ sender: NSButton) {
        let row = sender.tag
        guard row >= 0 && row < savedLayouts.count else { return }
        
        let event = NSApp.currentEvent
        if event?.type == .rightMouseDown || (event?.type == .leftMouseDown && event?.modifierFlags.contains(.control) == true) {
            self.savedLayouts[row].hotkey = nil
            LayoutPersistence.saveLayouts(self.savedLayouts)
            HotkeyManager.shared.unregisterHotkeyForLayout(at: row)
            self.layoutsTableView?.reloadData()
            return
        }

        let alert = NSAlert()
        alert.messageText = "Set Hotkey"
        alert.informativeText = "Hold modifier keys, then press key(s). Press Return to finish, Escape to cancel, or Delete to clear."

        let textField = NSTextField(frame: NSRect(x: 0, y: 0, width: 300, height: 24))
        textField.placeholderString = "Press keys..."
        textField.isEditable = true
        textField.isSelectable = true
        alert.accessoryView = textField

        alert.addButton(withTitle: "Set")
        alert.addButton(withTitle: "Clear")
        alert.addButton(withTitle: "Cancel")

        var eventMonitor: Any?
        var savedModifiers: NSEvent.ModifierFlags = []
        var capturedKeys: [UInt16] = []
        var keyStrings: [String] = []
        var currentModifiers: NSEvent.ModifierFlags = []

        eventMonitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .flagsChanged]) { event in
            if event.type == .flagsChanged {
                currentModifiers = event.modifierFlags.intersection([.command, .shift, .option, .control])
                if capturedKeys.isEmpty {
                    textField.stringValue = self.formatModifiersString(currentModifiers)
                }
                return event
            }
            
            if event.keyCode == 53 {
                NSApp.stopModal(withCode: .alertThirdButtonReturn)
                return nil
            }
            
            if event.keyCode == 51 {
                capturedKeys.removeAll()
                keyStrings.removeAll()
                savedModifiers = []
                textField.stringValue = self.formatModifiersString(currentModifiers)
                return nil
            }
            
            if event.keyCode == 36 {
                if savedModifiers.isEmpty {
                    textField.stringValue = "Include modifier key"
                    return nil
                }
                
                if capturedKeys.isEmpty {
                    textField.stringValue = "Press at least one key"
                    return nil
                }
                
                NSApp.stopModal(withCode: .alertFirstButtonReturn)
                return nil
            }

            let modifiers = event.modifierFlags.intersection([.command, .shift, .option, .control])
            if modifiers.isEmpty {
                textField.stringValue = "Hold modifier keys first"
                return nil
            }
            
            if savedModifiers.isEmpty {
                savedModifiers = modifiers
            } else if modifiers != savedModifiers {
                savedModifiers = modifiers
                capturedKeys.removeAll()
                keyStrings.removeAll()
            }

            if let keyChar = self.keyCodeToString(event.keyCode) {
                capturedKeys.append(event.keyCode)
                keyStrings.append(keyChar)
                textField.stringValue = self.formatHotkeyStringWithSequence(modifiers: savedModifiers, keyCodes: capturedKeys, keyStrings: keyStrings)
            }

            return nil
        }
        
        let response = alert.runModal()
        
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
        }
        
        if response == .alertSecondButtonReturn {
            self.savedLayouts[row].hotkey = nil
            LayoutPersistence.saveLayouts(self.savedLayouts)
            HotkeyManager.shared.unregisterHotkeyForLayout(at: row)
            self.layoutsTableView?.reloadData()
        } else if response == .alertFirstButtonReturn {
            if !capturedKeys.isEmpty && !savedModifiers.isEmpty {
                let firstKeyCode = capturedKeys[0]
                let finalKeyStrings = keyStrings.isEmpty ? capturedKeys.compactMap { self.keyCodeToString($0) } : keyStrings
                let fullKeyString = self.formatHotkeyStringWithSequence(modifiers: savedModifiers, keyCodes: capturedKeys, keyStrings: finalKeyStrings)
                
                let normalizedModifiers = HotkeyManager.normalizeModifiers(savedModifiers)
                let hotkey = HotkeyData(keyCode: firstKeyCode, modifiers: normalizedModifiers, keyString: fullKeyString)
                self.savedLayouts[row].hotkey = hotkey
                LayoutPersistence.saveLayouts(self.savedLayouts)

                HotkeyManager.shared.registerHotkey(hotkey, forLayoutIndex: row) { [weak self] in
                    self?.applyLayoutAtIndex(at: row, showWindow: false)
                }
            }
            self.layoutsTableView?.reloadData()
        }
    }
    
    private func formatModifiersString(_ modifiers: NSEvent.ModifierFlags) -> String {
        var parts: [String] = []
        if modifiers.contains(.command) { parts.append("⌘") }
        if modifiers.contains(.shift) { parts.append("⇧") }
        if modifiers.contains(.option) { parts.append("⌥") }
        if modifiers.contains(.control) { parts.append("⌃") }
        return parts.joined()
    }
    
    private func formatHotkeyStringWithSequence(modifiers: NSEvent.ModifierFlags, keyCodes: [UInt16], keyStrings: [String]) -> String {
        var parts: [String] = []
        
        if modifiers.contains(.command) { parts.append("⌘") }
        if modifiers.contains(.shift) { parts.append("⇧") }
        if modifiers.contains(.option) { parts.append("⌥") }
        if modifiers.contains(.control) { parts.append("⌃") }
        
        parts.append(contentsOf: keyStrings)
        
        return parts.joined()
    }

    private func formatHotkeyString(keyCode: UInt16, modifiers: NSEvent.ModifierFlags) -> String {
        var parts: [String] = []

        if modifiers.contains(.command) {
            parts.append("⌘")
        }
        if modifiers.contains(.shift) {
            parts.append("⇧")
        }
        if modifiers.contains(.option) {
            parts.append("⌥")
        }
        if modifiers.contains(.control) {
            parts.append("⌃")
        }

        if let keyChar = keyCodeToString(keyCode) {
            parts.append(keyChar)
        } else {
            parts.append("Key\(keyCode)")
        }

        return parts.joined()
    }

    private func keyCodeToString(_ keyCode: UInt16) -> String? {
        let keyMap: [UInt16: String] = [
            0: "A", 1: "S", 2: "D", 3: "F", 4: "H", 5: "G", 6: "Z", 7: "X",
            8: "C", 9: "V", 11: "B", 12: "Q", 13: "W", 14: "E", 15: "R",
            16: "Y", 17: "T", 31: "O", 32: "U", 34: "I", 35: "P",
            37: "L", 38: "J", 40: "K", 45: "N", 46: "M",
            18: "1", 19: "2", 20: "3", 21: "4", 22: "5", 23: "6", 24: "7", 25: "8", 26: "9", 27: "0",
            28: "-", 29: "=", 30: "[", 33: "]", 36: "Return", 39: ";", 41: "'",
            42: "\\", 43: ",", 44: "/", 47: ".", 48: "Tab", 49: "Space", 50: "`", 51: "Delete", 53: "Escape",
            123: "←", 124: "→", 125: "↓", 126: "↑",
            96: "F5", 97: "F6", 98: "F7", 99: "F3", 100: "F8", 101: "F9",
            103: "F11", 105: "F13", 106: "F16", 107: "F14", 109: "F10",
            111: "F12", 113: "F15", 114: "Help", 115: "Home", 116: "Page Up",
            117: "Delete Forward", 118: "F4", 119: "End", 120: "F2",
            121: "Page Down", 122: "F1"
        ]
        return keyMap[keyCode]
    }
}

extension Collection {
    subscript(safe index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}

extension ViewController {
    func setHotkey(_ hotkey: HotkeyData?, forLayoutAt index: Int) {
        guard index >= 0 && index < savedLayouts.count else { return }
        savedLayouts[index].hotkey = hotkey
        LayoutPersistence.saveLayouts(savedLayouts)
        
        if let hotkey = hotkey {
            HotkeyManager.shared.registerHotkey(hotkey, forLayoutIndex: index) { [weak self] in
                self?.applyLayoutAtIndex(at: index, showWindow: false)
            }
        } else {
            HotkeyManager.shared.unregisterHotkeyForLayout(at: index)
        }
        
        layoutsTableView?.reloadData()
    }
    
    @objc func saveLayout() {
        showSaveLayoutPopup { [weak self] name in
            guard let self = self, !name.isEmpty else { return }

            let windows = WindowCapture.captureCurrentLayout()

            let layout = LayoutData(
                name: name,
                windows: windows,
                dateCreated: Date()
            )

            self.savedLayouts.append(layout)
            self.saveLayouts()
            self.layoutsTableView?.reloadData()
        }
    }

    @objc func applyLayout() {
        var row = layoutsTableView?.selectedRow ?? -1
        if row < 0, !savedLayouts.isEmpty {
            row = 0
            layoutsTableView?.selectRowIndexes(IndexSet(integer: 0), byExtendingSelection: false)
        }
        guard row >= 0, row < savedLayouts.count else { return }
        applyLayoutAtIndex(at: row)
    }

    @objc func deleteLayout() {
        var row = layoutsTableView?.selectedRow ?? -1
        if row < 0, !savedLayouts.isEmpty { row = 0 }
        guard row >= 0, row < savedLayouts.count else { return }

        savedLayouts.remove(at: row)
        saveLayouts()
        layoutsTableView?.reloadData()
    }
    
    @objc func updateLayout(_ sender: NSButton) {
        let row = sender.tag
        guard row >= 0 && row < savedLayouts.count else { return }
        
        let windows = WindowCapture.captureCurrentLayout()
        
        if windows.isEmpty {
            if let cellView = layoutsTableView?.view(atColumn: 0, row: row, makeIfNecessary: false) as? LayoutTableCellView {
                cellView.showStatus("Update failed: No windows found", isSuccess: false)
            }
            return
        }
        
        let layout = savedLayouts[row]
        let updatedLayout = LayoutData(
            name: layout.name,
            windows: windows,
            dateCreated: layout.dateCreated,
            hotkey: layout.hotkey
        )
        
        savedLayouts[row] = updatedLayout
        saveLayouts()
        
        if let cellView = layoutsTableView?.view(atColumn: 0, row: row, makeIfNecessary: false) as? LayoutTableCellView {
            cellView.showStatus("Layout updated successfully", isSuccess: true)
        }
    }

}

