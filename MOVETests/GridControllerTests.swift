import XCTest
import Cocoa
@testable import MOVE

final class GridControllerTests: XCTestCase {
    var gridController: GridController!
    
    override func setUp() {
        super.setUp()
        gridController = GridController()
        _ = gridController.view
    }
    
    override func tearDown() {
        gridController = nil
        super.tearDown()
    }
    
    func testGridControllerInitialization() {
        XCTAssertNotNil(gridController, "GridController should initialize")
    }
    
    func testTotalWindowsInitialValue() {
        XCTAssertEqual(gridController.totalWindows, 12, "Default total windows should be 12")
    }
    
    func testSelectedRowPositionDefault() {
        XCTAssertEqual(gridController.selectedRowPosition, .none, "Default row position should be none")
    }
    
    func testAdditionalRowsInitialValue() {
        XCTAssertEqual(gridController.additionalRows, 0, "Default additional rows should be 0")
    }
    
    func testGridIconCreation() {
        let icon = gridController.createGridIcon(windowCount: 12, size: NSSize(width: 40, height: 40))
        XCTAssertNotNil(icon, "Should create grid icon")
        XCTAssertGreaterThan(icon.size.width, 0, "Icon should have width")
        XCTAssertGreaterThan(icon.size.height, 0, "Icon should have height")
    }
    
    func testRowPositionEnum() {
        XCTAssertEqual(GridController.RowPosition.upper.rawValue, "Upper")
        XCTAssertEqual(GridController.RowPosition.lower.rawValue, "Lower")
        XCTAssertEqual(GridController.RowPosition.middle.rawValue, "Middle")
        XCTAssertEqual(GridController.RowPosition.none.rawValue, "None")
    }
}

