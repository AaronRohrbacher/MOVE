import Cocoa

class LayoutTableCellView: NSTableCellView {
    static let titleFieldTag = 9001
    static let infoFieldTag = 9002
    static let updateButtonTag = 9003
    static let statusFieldTag = 9004
    static let detailsFieldTag = 9005

    @IBOutlet weak var titleField: NSTextField? {
        didSet { textField = titleField }
    }
    @IBOutlet weak var infoField: NSTextField?
    @IBOutlet weak var updateButton: NSButton?
    @IBOutlet weak var statusField: NSTextField?
    var detailsField: NSTextField?

    override func awakeFromNib() {
        super.awakeFromNib()
        resolveFallbackOutlets()
        setupUpdateButton()
        setupLayoutPriorities()
        setupDetailsField()
    }
    
    private func setupLayoutPriorities() {
        titleField?.setContentHuggingPriority(NSLayoutConstraint.Priority(1), for: .horizontal)
        titleField?.setContentCompressionResistancePriority(NSLayoutConstraint.Priority(250), for: .horizontal)
        infoField?.setContentHuggingPriority(NSLayoutConstraint.Priority(1), for: .horizontal)
        infoField?.setContentCompressionResistancePriority(NSLayoutConstraint.Priority(250), for: .horizontal)
        updateButton?.setContentHuggingPriority(NSLayoutConstraint.Priority(1000), for: .horizontal)
        updateButton?.setContentCompressionResistancePriority(NSLayoutConstraint.Priority(1000), for: .horizontal)
    }
    
    private func setupDetailsField() {
        if detailsField == nil {
            let details = NSTextField(labelWithString: "")
            details.font = NSFont.systemFont(ofSize: 9)
            details.textColor = NSColor.secondaryLabelColor
            details.translatesAutoresizingMaskIntoConstraints = false
            details.tag = Self.detailsFieldTag
            details.lineBreakMode = .byTruncatingTail
            details.maximumNumberOfLines = 2
            addSubview(details)
            
            NSLayoutConstraint.activate([
                details.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
                details.trailingAnchor.constraint(lessThanOrEqualTo: updateButton?.leadingAnchor ?? trailingAnchor, constant: -8),
                details.topAnchor.constraint(equalTo: infoField?.bottomAnchor ?? titleField?.bottomAnchor ?? topAnchor, constant: 2)
            ])
            
            detailsField = details
        }
    }

    func configure(title: String, info: String, details: String? = nil, tooltip: String? = nil, row: Int, target: AnyObject?, updateAction: Selector?) {
        resolveFallbackOutlets()
        setupLayoutPriorities()
        setupDetailsField()
        
        titleField?.stringValue = title
        infoField?.stringValue = info
        
        if let detailText = details, !detailText.isEmpty {
            detailsField?.stringValue = detailText
            detailsField?.isHidden = false
        } else {
            detailsField?.stringValue = ""
            detailsField?.isHidden = true
        }
        
        if let tooltipText = tooltip {
            self.toolTip = tooltipText
        }
        
        if let button = updateButton {
            button.tag = row
            button.target = target
            button.action = updateAction
        }
        
        statusField?.stringValue = ""
        statusField?.isHidden = true
    }
    
    func showStatus(_ message: String, isSuccess: Bool) {
        statusField?.stringValue = message
        statusField?.textColor = isSuccess ? .systemGreen : .systemRed
        statusField?.isHidden = false
        infoField?.isHidden = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [weak self] in
            self?.statusField?.stringValue = ""
            self?.statusField?.isHidden = true
            self?.infoField?.isHidden = false
        }
    }

    private func setupUpdateButton() {
        if updateButton == nil {
            updateButton = viewWithTag(Self.updateButtonTag) as? NSButton
        }
        
        if let button = updateButton {
            button.bezelStyle = .rounded
            button.controlSize = .small
            button.font = NSFont.systemFont(ofSize: 10)
        }
        
        if statusField == nil {
            let status = NSTextField(labelWithString: "")
            status.font = NSFont.systemFont(ofSize: 9, weight: .medium)
            status.textColor = .systemGreen
            status.translatesAutoresizingMaskIntoConstraints = false
            status.tag = Self.statusFieldTag
            status.isHidden = true
            status.alignment = .center
            addSubview(status)
            
            NSLayoutConstraint.activate([
                status.centerXAnchor.constraint(equalTo: centerXAnchor),
                status.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 8),
                status.trailingAnchor.constraint(lessThanOrEqualTo: updateButton!.leadingAnchor, constant: -8),
                status.topAnchor.constraint(equalTo: infoField?.bottomAnchor ?? titleField?.bottomAnchor ?? topAnchor, constant: 3),
                status.heightAnchor.constraint(equalToConstant: 11)
            ])
            
            statusField = status
        }
    }
    
    
    private func resolveFallbackOutlets() {
        if titleField == nil {
            titleField = viewWithTag(Self.titleFieldTag) as? NSTextField
            if textField == nil {
                textField = titleField
            }
        }
        if infoField == nil {
            infoField = viewWithTag(Self.infoFieldTag) as? NSTextField
        }
        if updateButton == nil {
            updateButton = viewWithTag(Self.updateButtonTag) as? NSButton
        }
        if statusField == nil {
            statusField = viewWithTag(Self.statusFieldTag) as? NSTextField
        }
        if detailsField == nil {
            detailsField = viewWithTag(Self.detailsFieldTag) as? NSTextField
        }
    }
}
