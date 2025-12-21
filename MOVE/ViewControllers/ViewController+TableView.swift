import Cocoa


extension ViewController: NSTableViewDataSource {
    func numberOfRows(in _: NSTableView) -> Int {
        return savedLayouts.count
    }
}

extension ViewController: NSTableViewDelegate {
    func tableView(_ tableView: NSTableView, shouldSelectRow row: Int) -> Bool {
        return true
    }

    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        guard row < savedLayouts.count else { return nil }
        let layout = savedLayouts[row]

        if tableColumn?.identifier.rawValue == "layoutName" {
            if let cellView = tableView.makeView(withIdentifier: NSUserInterfaceItemIdentifier("LayoutCell"), owner: self) as? LayoutTableCellView {
                let windowCount = layout.windows.count

                cellView.configure(
                    title: layout.name,
                    info: "\(windowCount) window\(windowCount == 1 ? "" : "s")",
                    row: row,
                    target: self,
                    updateAction: #selector(updateLayout(_:))
                )

                return cellView
            }

            let cellView = LayoutTableCellView()
            cellView.identifier = NSUserInterfaceItemIdentifier("LayoutCell")
            
            let titleField = NSTextField(labelWithString: "")
            titleField.translatesAutoresizingMaskIntoConstraints = false
            titleField.font = NSFont.systemFont(ofSize: 13)
            titleField.lineBreakMode = .byTruncatingTail
            titleField.setContentHuggingPriority(NSLayoutConstraint.Priority(1), for: .horizontal)
            cellView.addSubview(titleField)
            cellView.textField = titleField
            cellView.titleField = titleField

            let infoField = NSTextField(labelWithString: "")
            infoField.translatesAutoresizingMaskIntoConstraints = false
            infoField.font = NSFont.systemFont(ofSize: 10)
            infoField.textColor = NSColor.secondaryLabelColor
            infoField.lineBreakMode = .byTruncatingTail
            infoField.setContentHuggingPriority(NSLayoutConstraint.Priority(1), for: .horizontal)
            cellView.addSubview(infoField)
            cellView.infoField = infoField

            let updateButton = NSButton(title: "Update Layout", target: self, action: #selector(updateLayout(_:)))
            updateButton.bezelStyle = .rounded
            updateButton.controlSize = .small
            updateButton.font = NSFont.systemFont(ofSize: 9)
            updateButton.translatesAutoresizingMaskIntoConstraints = false
            updateButton.setContentHuggingPriority(NSLayoutConstraint.Priority(1000), for: .horizontal)
            updateButton.setContentCompressionResistancePriority(NSLayoutConstraint.Priority(1000), for: .horizontal)
            updateButton.tag = row
            cellView.addSubview(updateButton)
            cellView.updateButton = updateButton

            NSLayoutConstraint.activate([
                titleField.leadingAnchor.constraint(equalTo: cellView.leadingAnchor, constant: 8),
                titleField.topAnchor.constraint(equalTo: cellView.topAnchor, constant: 8),
                titleField.trailingAnchor.constraint(equalTo: updateButton.leadingAnchor, constant: -6),

                infoField.leadingAnchor.constraint(equalTo: cellView.leadingAnchor, constant: 8),
                infoField.topAnchor.constraint(equalTo: titleField.bottomAnchor, constant: 3),
                infoField.trailingAnchor.constraint(equalTo: updateButton.leadingAnchor, constant: -6),
                infoField.bottomAnchor.constraint(lessThanOrEqualTo: cellView.bottomAnchor, constant: -8),
                
                updateButton.trailingAnchor.constraint(equalTo: cellView.trailingAnchor, constant: -4),
                updateButton.centerYAnchor.constraint(equalTo: cellView.centerYAnchor),
                updateButton.widthAnchor.constraint(equalToConstant: 85),
                updateButton.heightAnchor.constraint(equalToConstant: 18)
            ])

            let windowCount = layout.windows.count
            titleField.stringValue = layout.name
            infoField.stringValue = "\(windowCount) window\(windowCount == 1 ? "" : "s")"

            return cellView
        } else if tableColumn?.identifier.rawValue == "hotkey" {
            if let cellView = tableView.makeView(withIdentifier: NSUserInterfaceItemIdentifier("HotkeyButton"), owner: self) as? HotkeyTableCellView,
               cellView.hotkeyButton != nil {
                let defaultText = (tableColumn?.dataCell as? NSTextFieldCell)?.title ?? "Click to set hotkey"
                cellView.configure(
                    with: layout.hotkey?.keyString,
                    defaultText: defaultText,
                    row: row,
                    target: self,
                    action: #selector(hotkeyButtonClicked(_:))
                )
                return cellView
            } else {
                let button = NSButton()
                button.identifier = NSUserInterfaceItemIdentifier("HotkeyButton")
                button.bezelStyle = .rounded
                button.isBordered = false
                button.font = NSFont.systemFont(ofSize: 9)
                button.controlSize = .mini
                button.alignment = .center
                button.wantsLayer = true
                button.layer?.cornerRadius = 2
                button.layer?.backgroundColor = NSColor.controlBackgroundColor.cgColor
                button.layer?.borderWidth = 0.5
                button.layer?.borderColor = NSColor.separatorColor.cgColor

                button.target = self
                button.action = #selector(hotkeyButtonClicked(_:))
                button.tag = row
                let hotkeyText = layout.hotkey?.keyString ?? "Set"
                button.title = hotkeyText
                button.contentTintColor = layout.hotkey != nil ? .controlAccentColor : .secondaryLabelColor
                return button
            }
        }

        return nil
    }

    func tableView(_: NSTableView, heightOfRow _: Int) -> CGFloat {
        return 52
    }

    private func registerHotkeyForLayout(at index: Int) {
        guard index >= 0 && index < savedLayouts.count else { return }
        guard let hotkey = savedLayouts[index].hotkey else {
            HotkeyManager.shared.unregisterHotkeyForLayout(at: index)
            return
        }

        HotkeyManager.shared.registerHotkey(hotkey, forLayoutIndex: index) { [weak self] in
            guard let self = self, index < self.savedLayouts.count else { return }
            DispatchQueue.main.async {
                self.applyLayoutAtIndex(at: index, showWindow: false)
            }
        }
    }

    func applyLayoutAtIndex(at index: Int, showWindow: Bool = true) {
        guard index >= 0 && index < savedLayouts.count else { return }
        
        if showWindow {
            NSApp.activate(ignoringOtherApps: true)
            if let window = view.window {
                window.makeKeyAndOrderFront(nil)
            }
        }
        
        let layout = savedLayouts[index]
        restoreLayout(layout, showWindow: showWindow)
    }

    func registerAllHotkeys() {
        HotkeyManager.shared.unregisterAll()
        for (index, layout) in savedLayouts.enumerated() {
            if layout.hotkey != nil {
                registerHotkeyForLayout(at: index)
            }
        }
    }
}

