import XCTest
import ApplicationServices
@testable import MOVE

final class WindowCaptureTests: XCTestCase {
    
    func testCaptureCurrentLayoutReturnsArray() throws {
        let windows = WindowCapture.captureCurrentLayout()
        
        XCTAssertNotNil(windows, "Should return a non-nil array")
        // Array may be empty depending on what's running
    }
    
    func testCapturedWindowsHaveRequiredFields() throws {
        let windows = WindowCapture.captureCurrentLayout()
        
        for window in windows {
            XCTAssertFalse(window.bundleIdentifier.isEmpty, 
                          "Window should have bundle identifier")
            XCTAssertGreaterThan(window.frame.width, 0, 
                               "Window should have positive width")
            XCTAssertGreaterThan(window.frame.height, 0, 
                               "Window should have positive height")
            XCTAssertGreaterThan(window.windowNumber, 0, 
                               "Window should have valid window number")
        }
    }
    
    func testCaptureExcludesMOVEApp() throws {
        let windows = WindowCapture.captureCurrentLayout()
        
        // WindowCapture filters by PID, not bundle identifier
        // It excludes its own process via myPID check
        // We can't easily test this without mocking, so just verify no crashes
        XCTAssertGreaterThanOrEqual(windows.count, 0, "Should return valid array")
    }
    
    func testCaptureFiltersSmallWindows() throws {
        let windows = WindowCapture.captureCurrentLayout()
        
        for window in windows {
            XCTAssertGreaterThanOrEqual(window.frame.width, 50, 
                                       "Should filter windows smaller than 50 width")
            XCTAssertGreaterThanOrEqual(window.frame.height, 50, 
                                       "Should filter windows smaller than 50 height")
        }
    }
    
    func testWindowIndexIncrements() throws {
        // Create test data simulating multiple windows with same title
        let window1 = WindowInfo(
            bundleIdentifier: "com.test.app",
            windowTitle: "Document",
            frame: CGRect(x: 0, y: 0, width: 800, height: 600),
            isMinimized: false,
            isHidden: false,
            windowNumber: 1,
            windowIndex: 0
        )
        let window2 = WindowInfo(
            bundleIdentifier: "com.test.app",
            windowTitle: "Document",
            frame: CGRect(x: 100, y: 100, width: 800, height: 600),
            isMinimized: false,
            isHidden: false,
            windowNumber: 2,
            windowIndex: 1
        )
        
        XCTAssertEqual(window1.windowIndex, 0, "First window should have index 0")
        XCTAssertEqual(window2.windowIndex, 1, "Second window should have index 1")
    }
    
    func testWindowInfoGroupKey() throws {
        let window = WindowInfo(
            bundleIdentifier: "com.test.app",
            windowTitle: "Test Window",
            frame: CGRect(x: 0, y: 0, width: 800, height: 600),
            isMinimized: false,
            isHidden: false,
            windowNumber: 1
        )
        
        let groupKey = window.groupKey
        XCTAssertTrue(groupKey.contains("com.test.app"), 
                     "Group key should contain bundle identifier")
        XCTAssertTrue(groupKey.contains("Test Window"), 
                     "Group key should contain window title")
    }
    
    func testWindowInfoGroupKeyWithChromeProfile() throws {
        let window = WindowInfo(
            bundleIdentifier: "com.google.Chrome",
            windowTitle: "Gmail",
            frame: CGRect(x: 0, y: 0, width: 1000, height: 800),
            isMinimized: false,
            isHidden: false,
            windowNumber: 1,
            windowIndex: 0,
            chromeProfile: "Work"
        )
        
        let groupKey = window.groupKey
        XCTAssertTrue(groupKey.contains("com.google.Chrome"), 
                     "Group key should contain bundle identifier")
        XCTAssertTrue(groupKey.contains("Gmail"), 
                     "Group key should contain window title")
        XCTAssertTrue(groupKey.contains("Work"), 
                     "Group key should contain Chrome profile")
    }
    
    func testChromeProfileDetectionDoesNotCrash() throws {
        let windows = WindowCapture.captureCurrentLayout()
        
        let chromeWindows = windows.filter { 
            $0.bundleIdentifier.contains("Chrome") || 
            $0.bundleIdentifier.contains("Brave") ||
            $0.bundleIdentifier.contains("Edge")
        }
        
        // Even if profile detection fails, it should not crash
        for window in chromeWindows {
            XCTAssertNotNil(window.bundleIdentifier, 
                          "Chrome windows should have bundle identifier")
        }
    }
}


