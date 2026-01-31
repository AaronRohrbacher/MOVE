import XCTest
import Cocoa
@testable import MOVE

final class WindowInfoTests: XCTestCase {
    
    func testWindowInfoInitialization() {
        let window = WindowInfo(
            bundleIdentifier: "com.test",
            windowTitle: "Test",
            frame: CGRect(x: 100, y: 200, width: 800, height: 600),
            isMinimized: false,
            isHidden: false,
            windowNumber: 123
        )
        
        XCTAssertEqual(window.bundleIdentifier, "com.test")
        XCTAssertEqual(window.windowTitle, "Test")
        XCTAssertEqual(window.frame.origin.x, 100)
        XCTAssertEqual(window.frame.origin.y, 200)
        XCTAssertEqual(window.frame.width, 800)
        XCTAssertEqual(window.frame.height, 600)
        XCTAssertFalse(window.isMinimized)
        XCTAssertFalse(window.isHidden)
        XCTAssertEqual(window.windowNumber, 123)
    }
    
    func testWindowInfoWithIndex() {
        let window = WindowInfo(
            bundleIdentifier: "com.test",
            windowTitle: "Test",
            frame: CGRect(x: 0, y: 0, width: 100, height: 100),
            isMinimized: false,
            isHidden: false,
            windowNumber: 1,
            windowIndex: 5
        )
        
        XCTAssertEqual(window.windowIndex, 5)
    }
    
    func testWindowInfoWithChromeProfile() {
        let window = WindowInfo(
            bundleIdentifier: "com.google.Chrome",
            windowTitle: "Test",
            frame: CGRect(x: 0, y: 0, width: 100, height: 100),
            isMinimized: false,
            isHidden: false,
            windowNumber: 1,
            chromeProfile: "Profile 1"
        )
        
        XCTAssertEqual(window.chromeProfile, "Profile 1")
    }
    
    func testWindowInfoGroupKeyWithoutProfile() {
        let window = WindowInfo(
            bundleIdentifier: "com.apple.finder",
            windowTitle: "Desktop",
            frame: CGRect(x: 0, y: 0, width: 800, height: 600),
            isMinimized: false,
            isHidden: false,
            windowNumber: 1
        )
        
        let groupKey = window.groupKey
        XCTAssertTrue(groupKey.contains("com.apple.finder"))
        XCTAssertTrue(groupKey.contains("Desktop"))
    }
    
    func testWindowInfoGroupKeyWithProfile() {
        let window = WindowInfo(
            bundleIdentifier: "com.google.Chrome",
            windowTitle: "Test",
            frame: CGRect(x: 0, y: 0, width: 100, height: 100),
            isMinimized: false,
            isHidden: false,
            windowNumber: 1,
            chromeProfile: "Work"
        )
        
        let groupKey = window.groupKey
        XCTAssertTrue(groupKey.contains("com.google.Chrome"))
        XCTAssertTrue(groupKey.contains("Test"))
        XCTAssertTrue(groupKey.contains("Work"))
    }
    
    func testWindowInfoEncoding() throws {
        let window = WindowInfo(
            bundleIdentifier: "com.test",
            windowTitle: "Test",
            frame: CGRect(x: 0, y: 0, width: 100, height: 100),
            isMinimized: false,
            isHidden: false,
            windowNumber: 1
        )
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(window)
        XCTAssertGreaterThan(data.count, 0)
        
        let decoder = JSONDecoder()
        let decoded = try decoder.decode(WindowInfo.self, from: data)
        XCTAssertEqual(decoded.bundleIdentifier, window.bundleIdentifier)
        XCTAssertEqual(decoded.windowTitle, window.windowTitle)
        XCTAssertEqual(decoded.frame, window.frame)
    }
}
















