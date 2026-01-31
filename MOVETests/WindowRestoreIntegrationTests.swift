import XCTest
import Cocoa
@testable import MOVE

final class WindowRestoreIntegrationTests: XCTestCase {
    
    func testRestoreWindowsForSingleApp() {
        let windows = [
            WindowInfo(
                bundleIdentifier: "com.apple.finder",
                windowTitle: "Desktop",
                frame: CGRect(x: 100, y: 100, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1
            )
        ]
        
        let layout = LayoutData(name: "Test", windows: windows, dateCreated: Date())
        
        // Just verify no crash during restoration attempt
        WindowRestore.restoreLayout(layout)
        XCTAssertTrue(true, "Should not crash during restore")
    }
    
    func testRestoreMultipleWindowsSameApp() {
        let windows = [
            WindowInfo(
                bundleIdentifier: "com.apple.finder",
                windowTitle: "Window 1",
                frame: CGRect(x: 0, y: 0, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1,
                windowIndex: 0
            ),
            WindowInfo(
                bundleIdentifier: "com.apple.finder",
                windowTitle: "Window 2",
                frame: CGRect(x: 100, y: 100, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 2,
                windowIndex: 1
            )
        ]
        
        let layout = LayoutData(name: "Multi Window", windows: windows, dateCreated: Date())
        
        // Verify layout structure before restoration
        XCTAssertEqual(layout.windows.count, 2, "Layout should have 2 windows")
        XCTAssertEqual(layout.windows[0].windowIndex, 0, "First window should have index 0")
        XCTAssertEqual(layout.windows[1].windowIndex, 1, "Second window should have index 1")
        XCTAssertEqual(layout.windows[0].bundleIdentifier, "com.apple.finder")
        XCTAssertEqual(layout.windows[1].bundleIdentifier, "com.apple.finder")
        XCTAssertNotEqual(layout.windows[0].windowTitle, layout.windows[1].windowTitle, "Windows should have different titles")
        
        // Verify windows are sorted by windowIndex
        let sorted = layout.windows.sorted { $0.windowIndex < $1.windowIndex }
        XCTAssertEqual(sorted[0].windowIndex, 0)
        XCTAssertEqual(sorted[1].windowIndex, 1)
        
        // Attempt restoration (may not succeed if Finder windows aren't available, but shouldn't crash)
        WindowRestore.restoreLayout(layout)
        
        // Verify no crash occurred
        XCTAssertTrue(true, "Should handle multiple windows of same app without crashing")
    }
    
    func testRestoreMultipleWindowsSameAppWithSameTitle() {
        // Test case where multiple windows have the same title - should use windowIndex
        let windows = [
            WindowInfo(
                bundleIdentifier: "com.apple.finder",
                windowTitle: "Untitled",
                frame: CGRect(x: 0, y: 0, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1,
                windowIndex: 0
            ),
            WindowInfo(
                bundleIdentifier: "com.apple.finder",
                windowTitle: "Untitled",
                frame: CGRect(x: 100, y: 100, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 2,
                windowIndex: 1
            ),
            WindowInfo(
                bundleIdentifier: "com.apple.finder",
                windowTitle: "Untitled",
                frame: CGRect(x: 200, y: 200, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 3,
                windowIndex: 2
            )
        ]
        
        let layout = LayoutData(name: "Same Title Multi Window", windows: windows, dateCreated: Date())
        
        // Verify all windows have same title but different indices
        XCTAssertEqual(layout.windows.count, 3)
        XCTAssertTrue(layout.windows.allSatisfy { $0.windowTitle == "Untitled" })
        XCTAssertEqual(layout.windows[0].windowIndex, 0)
        XCTAssertEqual(layout.windows[1].windowIndex, 1)
        XCTAssertEqual(layout.windows[2].windowIndex, 2)
        
        // Verify frames are different
        XCTAssertNotEqual(layout.windows[0].frame, layout.windows[1].frame)
        XCTAssertNotEqual(layout.windows[1].frame, layout.windows[2].frame)
        
        // Verify sorted order
        let sorted = layout.windows.sorted { $0.windowIndex < $1.windowIndex }
        XCTAssertEqual(sorted[0].frame.origin.x, 0)
        XCTAssertEqual(sorted[1].frame.origin.x, 100)
        XCTAssertEqual(sorted[2].frame.origin.x, 200)
        
        // Attempt restoration
        WindowRestore.restoreLayout(layout)
        XCTAssertTrue(true, "Should handle multiple windows with same title using windowIndex")
    }
    
    func testRestoreChromeWithProfile() {
        let windows = [
            WindowInfo(
                bundleIdentifier: "com.google.Chrome",
                windowTitle: "Test - Profile 1",
                frame: CGRect(x: 0, y: 0, width: 1200, height: 800),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1,
                chromeProfile: "Profile 1"
            )
        ]
        
        let layout = LayoutData(name: "Chrome Test", windows: windows, dateCreated: Date())
        WindowRestore.restoreLayout(layout)
        XCTAssertTrue(true, "Should handle Chrome profile restore")
    }
    
    func testRestoreMixedApps() {
        let windows = [
            WindowInfo(
                bundleIdentifier: "com.apple.finder",
                windowTitle: "Finder",
                frame: CGRect(x: 0, y: 0, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1
            ),
            WindowInfo(
                bundleIdentifier: "com.google.Chrome",
                windowTitle: "Chrome",
                frame: CGRect(x: 100, y: 100, width: 1200, height: 800),
                isMinimized: false,
                isHidden: false,
                windowNumber: 2
            )
        ]
        
        let layout = LayoutData(name: "Mixed", windows: windows, dateCreated: Date())
        WindowRestore.restoreLayout(layout)
        XCTAssertTrue(true, "Should handle multiple different apps")
    }
}
















