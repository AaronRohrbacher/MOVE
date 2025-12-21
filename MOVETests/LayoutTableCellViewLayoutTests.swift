import XCTest
import Cocoa
@testable import MOVE

final class LayoutTableCellViewLayoutTests: XCTestCase {
    
    func testLayoutTableCellViewTextFieldsExpandToFillSpace() throws {
        let cellView = LayoutTableCellView()
        cellView.frame = NSRect(x: 0, y: 0, width: 300, height: 52)
        
        let titleField = NSTextField(labelWithString: "")
        titleField.translatesAutoresizingMaskIntoConstraints = false
        titleField.font = NSFont.systemFont(ofSize: 13)
        titleField.lineBreakMode = .byTruncatingTail
        titleField.setContentHuggingPriority(NSLayoutConstraint.Priority(1), for: .horizontal)
        cellView.addSubview(titleField)
        cellView.titleField = titleField
        
        let infoField = NSTextField(labelWithString: "")
        infoField.translatesAutoresizingMaskIntoConstraints = false
        infoField.font = NSFont.systemFont(ofSize: 10)
        infoField.textColor = NSColor.secondaryLabelColor
        infoField.lineBreakMode = .byTruncatingTail
        infoField.setContentHuggingPriority(NSLayoutConstraint.Priority(1), for: .horizontal)
        cellView.addSubview(infoField)
        cellView.infoField = infoField
        
        let updateButton = NSButton(title: "Update", target: nil, action: nil)
        updateButton.bezelStyle = .rounded
        updateButton.controlSize = .small
        updateButton.font = NSFont.systemFont(ofSize: 10)
        updateButton.translatesAutoresizingMaskIntoConstraints = false
        updateButton.setContentHuggingPriority(NSLayoutConstraint.Priority(1000), for: .horizontal)
        updateButton.setContentCompressionResistancePriority(NSLayoutConstraint.Priority(1000), for: .horizontal)
        cellView.addSubview(updateButton)
        cellView.updateButton = updateButton
        
        NSLayoutConstraint.activate([
            titleField.leadingAnchor.constraint(equalTo: cellView.leadingAnchor, constant: 8),
            titleField.topAnchor.constraint(equalTo: cellView.topAnchor, constant: 8),
            titleField.trailingAnchor.constraint(equalTo: updateButton.leadingAnchor, constant: -8),
            
            infoField.leadingAnchor.constraint(equalTo: cellView.leadingAnchor, constant: 8),
            infoField.topAnchor.constraint(equalTo: titleField.bottomAnchor, constant: 3),
            infoField.trailingAnchor.constraint(equalTo: updateButton.leadingAnchor, constant: -8),
            infoField.bottomAnchor.constraint(lessThanOrEqualTo: cellView.bottomAnchor, constant: -8),
            
            updateButton.trailingAnchor.constraint(equalTo: cellView.trailingAnchor, constant: -8),
            updateButton.centerYAnchor.constraint(equalTo: cellView.centerYAnchor),
            updateButton.widthAnchor.constraint(equalToConstant: 55),
            updateButton.heightAnchor.constraint(equalToConstant: 20)
        ])
        
        titleField.stringValue = "🖥️ This is a very long layout name that should not be cut off"
        infoField.stringValue = "5 windows, 2 icons"
        
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 400, height: 200), 
                             styleMask: [.borderless], backing: .buffered, defer: false)
        let containerView = NSView(frame: window.frame)
        window.contentView = containerView
        containerView.addSubview(cellView)
        
        cellView.needsLayout = true
        cellView.layoutSubtreeIfNeeded()
        containerView.needsLayout = true
        containerView.layoutSubtreeIfNeeded()
        
        for _ in 0..<3 {
            cellView.layoutSubtreeIfNeeded()
            containerView.layoutSubtreeIfNeeded()
            RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.05))
        }
        
        let buttonRightMargin = cellView.frame.maxX - updateButton.frame.maxX
        let spaceBetweenTitleAndButton = updateButton.frame.minX - titleField.frame.maxX
        let spaceBetweenInfoAndButton = updateButton.frame.minX - infoField.frame.maxX
        
        print("DEBUG: Cell width: \(cellView.frame.width)")
        print("DEBUG: Button right margin: \(buttonRightMargin)")
        print("DEBUG: Button width: \(updateButton.frame.width)")
        print("DEBUG: Title minX: \(titleField.frame.minX), maxX: \(titleField.frame.maxX)")
        print("DEBUG: Info minX: \(infoField.frame.minX), maxX: \(infoField.frame.maxX)")
        print("DEBUG: Button minX: \(updateButton.frame.minX), maxX: \(updateButton.frame.maxX)")
        print("DEBUG: Space title->button: \(spaceBetweenTitleAndButton)")
        print("DEBUG: Space info->button: \(spaceBetweenInfoAndButton)")
        
        XCTAssertEqual(buttonRightMargin, 8, accuracy: 2.0, 
                     "Button should be 8 points from right edge. Margin: \(buttonRightMargin)")
        
        XCTAssertEqual(updateButton.frame.width, 55, accuracy: 2.0, 
                     "Button should be 55 points wide. Actual: \(updateButton.frame.width)")
        
        XCTAssertGreaterThanOrEqual(titleField.frame.minX, 7, 
                                   "Title field should not be cut off on the left. MinX: \(titleField.frame.minX)")
        
        XCTAssertEqual(spaceBetweenTitleAndButton, 8, accuracy: 2.0,
                     "There should be exactly 8 points between title and button. Actual: \(spaceBetweenTitleAndButton)")
        
        XCTAssertGreaterThanOrEqual(infoField.frame.minX, 7,
                                   "Info field should not be cut off on the left. MinX: \(infoField.frame.minX)")
        
        XCTAssertEqual(spaceBetweenInfoAndButton, 8, accuracy: 2.0,
                     "There should be exactly 8 points between info and button. Actual: \(spaceBetweenInfoAndButton)")
        
        let availableWidth = cellView.frame.width - 8 - 8 - 55 - 8
        let titleWidth = titleField.frame.width
        XCTAssertGreaterThanOrEqual(titleWidth, availableWidth * 0.5, 
                                   "Title field should expand to fill available space. Title width: \(titleWidth), Available: \(availableWidth)")
    }
    
    func testLayoutTableCellViewWithShortText() throws {
        let cellView = LayoutTableCellView()
        cellView.frame = NSRect(x: 0, y: 0, width: 300, height: 52)
        
        let titleField = NSTextField(labelWithString: "Short")
        titleField.translatesAutoresizingMaskIntoConstraints = false
        titleField.font = NSFont.systemFont(ofSize: 13)
        titleField.lineBreakMode = .byTruncatingTail
        titleField.setContentHuggingPriority(NSLayoutConstraint.Priority(1), for: .horizontal)
        cellView.addSubview(titleField)
        cellView.titleField = titleField
        
        let infoField = NSTextField(labelWithString: "1 window")
        infoField.translatesAutoresizingMaskIntoConstraints = false
        infoField.font = NSFont.systemFont(ofSize: 10)
        infoField.textColor = NSColor.secondaryLabelColor
        infoField.lineBreakMode = .byTruncatingTail
        infoField.setContentHuggingPriority(NSLayoutConstraint.Priority(1), for: .horizontal)
        cellView.addSubview(infoField)
        cellView.infoField = infoField
        
        let updateButton = NSButton(title: "Update", target: nil, action: nil)
        updateButton.translatesAutoresizingMaskIntoConstraints = false
        updateButton.setContentHuggingPriority(NSLayoutConstraint.Priority(1000), for: .horizontal)
        updateButton.setContentCompressionResistancePriority(NSLayoutConstraint.Priority(1000), for: .horizontal)
        cellView.addSubview(updateButton)
        cellView.updateButton = updateButton
        
        NSLayoutConstraint.activate([
            titleField.leadingAnchor.constraint(equalTo: cellView.leadingAnchor, constant: 8),
            titleField.topAnchor.constraint(equalTo: cellView.topAnchor, constant: 8),
            titleField.trailingAnchor.constraint(equalTo: updateButton.leadingAnchor, constant: -8),
            
            infoField.leadingAnchor.constraint(equalTo: cellView.leadingAnchor, constant: 8),
            infoField.topAnchor.constraint(equalTo: titleField.bottomAnchor, constant: 3),
            infoField.trailingAnchor.constraint(equalTo: updateButton.leadingAnchor, constant: -8),
            
            updateButton.trailingAnchor.constraint(equalTo: cellView.trailingAnchor, constant: -8),
            updateButton.centerYAnchor.constraint(equalTo: cellView.centerYAnchor),
            updateButton.widthAnchor.constraint(equalToConstant: 55),
            updateButton.heightAnchor.constraint(equalToConstant: 20)
        ])
        
        cellView.layoutSubtreeIfNeeded()
        
        let expectation = XCTestExpectation(description: "Layout complete")
        DispatchQueue.main.async {
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 1.0)
        
        XCTAssertEqual(updateButton.frame.maxX, cellView.frame.maxX - 8, accuracy: 1.0)
        XCTAssertEqual(updateButton.frame.width, 55, accuracy: 1.0)
        
        XCTAssertEqual(titleField.frame.minX, 8, accuracy: 1.0)
        XCTAssertEqual(titleField.frame.maxX, updateButton.frame.minX - 8, accuracy: 1.0)
    }
    
    func testLayoutTableCellViewWithVeryWideCell() throws {
        let cellView = LayoutTableCellView()
        cellView.frame = NSRect(x: 0, y: 0, width: 600, height: 52)
        
        let titleField = NSTextField(labelWithString: "Wide Layout Test")
        titleField.translatesAutoresizingMaskIntoConstraints = false
        titleField.setContentHuggingPriority(NSLayoutConstraint.Priority(1), for: .horizontal)
        cellView.addSubview(titleField)
        cellView.titleField = titleField
        
        let infoField = NSTextField(labelWithString: "10 windows")
        infoField.translatesAutoresizingMaskIntoConstraints = false
        infoField.setContentHuggingPriority(NSLayoutConstraint.Priority(1), for: .horizontal)
        cellView.addSubview(infoField)
        cellView.infoField = infoField
        
        let updateButton = NSButton(title: "Update", target: nil, action: nil)
        updateButton.translatesAutoresizingMaskIntoConstraints = false
        updateButton.setContentHuggingPriority(NSLayoutConstraint.Priority(1000), for: .horizontal)
        cellView.addSubview(updateButton)
        cellView.updateButton = updateButton
        
        NSLayoutConstraint.activate([
            titleField.leadingAnchor.constraint(equalTo: cellView.leadingAnchor, constant: 8),
            titleField.topAnchor.constraint(equalTo: cellView.topAnchor, constant: 8),
            titleField.trailingAnchor.constraint(equalTo: updateButton.leadingAnchor, constant: -8),
            
            infoField.leadingAnchor.constraint(equalTo: cellView.leadingAnchor, constant: 8),
            infoField.topAnchor.constraint(equalTo: titleField.bottomAnchor, constant: 3),
            infoField.trailingAnchor.constraint(equalTo: updateButton.leadingAnchor, constant: -8),
            
            updateButton.trailingAnchor.constraint(equalTo: cellView.trailingAnchor, constant: -8),
            updateButton.centerYAnchor.constraint(equalTo: cellView.centerYAnchor),
            updateButton.widthAnchor.constraint(equalToConstant: 55),
            updateButton.heightAnchor.constraint(equalToConstant: 20)
        ])
        
        cellView.layoutSubtreeIfNeeded()
        
        let expectation = XCTestExpectation(description: "Layout complete")
        DispatchQueue.main.async {
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 1.0)
        
        XCTAssertGreaterThan(titleField.frame.width, 400, 
                           "Title field should expand in wide cell. Width: \(titleField.frame.width)")
        
        XCTAssertEqual(updateButton.frame.width, 55, accuracy: 1.0)
        XCTAssertEqual(updateButton.frame.maxX, cellView.frame.maxX - 8, accuracy: 1.0)
        
        let spaceBetween = updateButton.frame.minX - titleField.frame.maxX
        XCTAssertEqual(spaceBetween, 8, accuracy: 1.0, 
                     "Should be exactly 8 points between title and button. Actual: \(spaceBetween)")
    }
}

