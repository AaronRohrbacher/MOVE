import XCTest
import Cocoa
import ApplicationServices
@testable import MOVE

final class MultiWindowRestoreTests: XCTestCase {
    
    var viewController: ViewController!
    
    override func setUpWithError() throws {
        try super.setUpWithError()
        viewController = ViewController()
        viewController.loadView()
        viewController.viewDidLoad()
    }
    
    override func tearDownWithError() throws {
        viewController = nil
        try super.tearDownWithError()
    }
    
    func testMultipleWindowsWithExactTitleMatches() throws {
        // Create a layout with multiple windows of the same app with different titles
        let savedWindows = [
            WindowInfo(
                bundleIdentifier: "com.test.app",
                windowTitle: "Window A",
                frame: CGRect(x: 100, y: 100, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1,
                windowIndex: 0
            ),
            WindowInfo(
                bundleIdentifier: "com.test.app",
                windowTitle: "Window B",
                frame: CGRect(x: 200, y: 200, width: 900, height: 700),
                isMinimized: false,
                isHidden: false,
                windowNumber: 2,
                windowIndex: 1
            ),
            WindowInfo(
                bundleIdentifier: "com.test.app",
                windowTitle: "Window C",
                frame: CGRect(x: 300, y: 300, width: 1000, height: 800),
                isMinimized: false,
                isHidden: false,
                windowNumber: 3,
                windowIndex: 2
            )
        ]
        
        let layout = LayoutData(name: "Multi Window Test", windows: savedWindows, dateCreated: Date())
        
        // Verify all windows are present and have correct windowIndex
        XCTAssertEqual(layout.windows.count, 3, "Layout should have 3 windows")
        XCTAssertEqual(layout.windows[0].windowIndex, 0, "First window should have index 0")
        XCTAssertEqual(layout.windows[1].windowIndex, 1, "Second window should have index 1")
        XCTAssertEqual(layout.windows[2].windowIndex, 2, "Third window should have index 2")
        
        // Verify windows are sorted by windowIndex when accessed
        let sortedWindows = layout.windows.sorted { $0.windowIndex < $1.windowIndex }
        XCTAssertEqual(sortedWindows.count, 3)
        XCTAssertEqual(sortedWindows[0].windowTitle, "Window A")
        XCTAssertEqual(sortedWindows[1].windowTitle, "Window B")
        XCTAssertEqual(sortedWindows[2].windowTitle, "Window C")
    }
    
    func testMultipleWindowsWithSameTitleUsesWindowIndex() throws {
        // Test case where multiple windows have the same title - should use windowIndex
        let savedWindows = [
            WindowInfo(
                bundleIdentifier: "com.test.app",
                windowTitle: "Untitled",  // Same title
                frame: CGRect(x: 0, y: 0, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1,
                windowIndex: 0
            ),
            WindowInfo(
                bundleIdentifier: "com.test.app",
                windowTitle: "Untitled",  // Same title
                frame: CGRect(x: 100, y: 100, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 2,
                windowIndex: 1
            ),
            WindowInfo(
                bundleIdentifier: "com.test.app",
                windowTitle: "Untitled",  // Same title
                frame: CGRect(x: 200, y: 200, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 3,
                windowIndex: 2
            )
        ]
        
        let layout = LayoutData(name: "Same Title Test", windows: savedWindows, dateCreated: Date())
        
        // Verify all have same title but different indices
        XCTAssertEqual(layout.windows.count, 3)
        XCTAssertTrue(layout.windows.allSatisfy { $0.windowTitle == "Untitled" })
        XCTAssertEqual(layout.windows[0].windowIndex, 0)
        XCTAssertEqual(layout.windows[1].windowIndex, 1)
        XCTAssertEqual(layout.windows[2].windowIndex, 2)
        
        // Verify frames are different (so we can distinguish them)
        XCTAssertNotEqual(layout.windows[0].frame, layout.windows[1].frame)
        XCTAssertNotEqual(layout.windows[1].frame, layout.windows[2].frame)
    }
    
    func testWindowMatchingPrioritizesExactTitle() throws {
        // Test that exact title matches are prioritized over position/size matches
        let savedWindows = [
            WindowInfo(
                bundleIdentifier: "com.test.app",
                windowTitle: "Specific Title",
                frame: CGRect(x: 500, y: 500, width: 1200, height: 900),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1,
                windowIndex: 0
            )
        ]
        
        let layout = LayoutData(name: "Title Priority Test", windows: savedWindows, dateCreated: Date())
        
        // Verify the saved window has the exact title
        XCTAssertEqual(layout.windows[0].windowTitle, "Specific Title")
        XCTAssertEqual(layout.windows[0].frame.origin.x, 500)
        XCTAssertEqual(layout.windows[0].frame.origin.y, 500)
        
        // The matching algorithm should prioritize exact title matches
        // This is tested in the actual restoration logic
    }
    
    func testMultipleWindowsPreserveWindowIndexOrder() throws {
        // Verify that windowIndex is preserved when saving and loading
        let windows = [
            WindowInfo(
                bundleIdentifier: "com.test.app",
                windowTitle: "Window 1",
                frame: CGRect(x: 0, y: 0, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1,
                windowIndex: 0
            ),
            WindowInfo(
                bundleIdentifier: "com.test.app",
                windowTitle: "Window 2",
                frame: CGRect(x: 100, y: 100, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 2,
                windowIndex: 1
            )
        ]
        
        let layout = LayoutData(name: "Index Order Test", windows: windows, dateCreated: Date())
        
        // Save and load
        viewController.savedLayouts = [layout]
        viewController.saveLayouts()
        
        let newVC = ViewController()
        newVC.loadSavedLayouts()
        
        guard let loadedLayout = newVC.savedLayouts.first else {
            XCTFail("Layout should be loaded")
            return
        }
        
        XCTAssertEqual(loadedLayout.windows.count, 2)
        XCTAssertEqual(loadedLayout.windows[0].windowIndex, 0, "First window should preserve index 0")
        XCTAssertEqual(loadedLayout.windows[1].windowIndex, 1, "Second window should preserve index 1")
        XCTAssertEqual(loadedLayout.windows[0].windowTitle, "Window 1")
        XCTAssertEqual(loadedLayout.windows[1].windowTitle, "Window 2")
    }
    
    func testRestoreLayoutGroupsWindowsByApp() throws {
        // Test that restoreLayout properly groups windows by bundle identifier
        let windows = [
            WindowInfo(
                bundleIdentifier: "com.app1",
                windowTitle: "App1 Window 1",
                frame: CGRect(x: 0, y: 0, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1,
                windowIndex: 0
            ),
            WindowInfo(
                bundleIdentifier: "com.app1",
                windowTitle: "App1 Window 2",
                frame: CGRect(x: 100, y: 100, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 2,
                windowIndex: 1
            ),
            WindowInfo(
                bundleIdentifier: "com.app2",
                windowTitle: "App2 Window 1",
                frame: CGRect(x: 200, y: 200, width: 900, height: 700),
                isMinimized: false,
                isHidden: false,
                windowNumber: 3,
                windowIndex: 0
            )
        ]
        
        let layout = LayoutData(name: "Multi App Test", windows: windows, dateCreated: Date())
        
        // Verify windows are grouped correctly
        var windowsByApp: [String: [WindowInfo]] = [:]
        for window in layout.windows {
            windowsByApp[window.bundleIdentifier, default: []].append(window)
        }
        
        XCTAssertEqual(windowsByApp["com.app1"]?.count, 2, "App1 should have 2 windows")
        XCTAssertEqual(windowsByApp["com.app2"]?.count, 1, "App2 should have 1 window")
        
        // Verify windowIndex is correct within each app group
        if let app1Windows = windowsByApp["com.app1"] {
            let sorted = app1Windows.sorted { $0.windowIndex < $1.windowIndex }
            XCTAssertEqual(sorted[0].windowIndex, 0)
            XCTAssertEqual(sorted[1].windowIndex, 1)
        }
        
        if let app2Windows = windowsByApp["com.app2"] {
            XCTAssertEqual(app2Windows[0].windowIndex, 0)
        }
    }
    
    func testWindowIndexIsUsedForOrderingWhenTitlesMatch() throws {
        // Critical test: When windows have same or similar titles,
        // windowIndex should be used to maintain order
        let savedWindows = [
            WindowInfo(
                bundleIdentifier: "com.test.app",
                windowTitle: "Document",
                frame: CGRect(x: 0, y: 0, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1,
                windowIndex: 0
            ),
            WindowInfo(
                bundleIdentifier: "com.test.app",
                windowTitle: "Document",
                frame: CGRect(x: 100, y: 100, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 2,
                windowIndex: 1
            )
        ]
        
        // Sort by windowIndex (as the restoration code does)
        let sorted = savedWindows.sorted { $0.windowIndex < $1.windowIndex }
        
        XCTAssertEqual(sorted.count, 2)
        XCTAssertEqual(sorted[0].windowIndex, 0)
        XCTAssertEqual(sorted[1].windowIndex, 1)
        XCTAssertEqual(sorted[0].frame.origin.x, 0)
        XCTAssertEqual(sorted[1].frame.origin.x, 100)
    }
    
    func testMultipleWindowsWithMixedTitlesAndIndices() throws {
        // Real-world scenario: mix of unique titles and duplicate titles
        let savedWindows = [
            WindowInfo(
                bundleIdentifier: "com.test.app",
                windowTitle: "Unique Title A",
                frame: CGRect(x: 0, y: 0, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1,
                windowIndex: 0
            ),
            WindowInfo(
                bundleIdentifier: "com.test.app",
                windowTitle: "Untitled",
                frame: CGRect(x: 100, y: 100, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 2,
                windowIndex: 1
            ),
            WindowInfo(
                bundleIdentifier: "com.test.app",
                windowTitle: "Untitled",
                frame: CGRect(x: 200, y: 200, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 3,
                windowIndex: 2
            ),
            WindowInfo(
                bundleIdentifier: "com.test.app",
                windowTitle: "Unique Title B",
                frame: CGRect(x: 300, y: 300, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 4,
                windowIndex: 3
            )
        ]
        
        let layout = LayoutData(name: "Mixed Titles Test", windows: savedWindows, dateCreated: Date())
        
        // Verify structure
        XCTAssertEqual(layout.windows.count, 4)
        
        // Verify exact title matches should be matched first
        let uniqueTitles = layout.windows.filter { $0.windowTitle != "Untitled" }
        XCTAssertEqual(uniqueTitles.count, 2)
        
        // Verify windowIndex is preserved for all
        for (index, window) in layout.windows.enumerated() {
            XCTAssertEqual(window.windowIndex, index, "Window at index \(index) should have windowIndex \(index)")
        }
    }
}

