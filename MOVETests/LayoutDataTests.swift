import XCTest
import Cocoa
@testable import MOVE

final class LayoutDataTests: XCTestCase {
    
    func testLayoutDataInitialization() {
        let windows = [
            WindowInfo(
                bundleIdentifier: "com.test",
                windowTitle: "Test",
                frame: CGRect(x: 0, y: 0, width: 100, height: 100),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1
            )
        ]
        
        let layout = LayoutData(name: "Test Layout", windows: windows, dateCreated: Date())
        
        XCTAssertEqual(layout.name, "Test Layout")
        XCTAssertEqual(layout.windows.count, 1)
        XCTAssertNotNil(layout.dateCreated)
    }
    
    func testLayoutDataEncoding() throws {
        let windows = [
            WindowInfo(
                bundleIdentifier: "com.test",
                windowTitle: "Test",
                frame: CGRect(x: 0, y: 0, width: 100, height: 100),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1
            )
        ]
        
        let layout = LayoutData(name: "Test", windows: windows, dateCreated: Date())
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(layout)
        XCTAssertGreaterThan(data.count, 0)
        
        let decoder = JSONDecoder()
        let decoded = try decoder.decode(LayoutData.self, from: data)
        XCTAssertEqual(decoded.name, layout.name)
        XCTAssertEqual(decoded.windows.count, layout.windows.count)
    }
    
    func testLayoutDataWithHotkey() {
        let hotkey = HotkeyData(keyCode: 0, modifiers: 0, keyString: "⌘1")
        let layout = LayoutData(name: "With Hotkey", windows: [], dateCreated: Date(), hotkey: hotkey)
        
        XCTAssertNotNil(layout.hotkey)
        XCTAssertEqual(layout.hotkey?.keyCode, 0)
        XCTAssertEqual(layout.hotkey?.keyString, "⌘1")
    }
    
    func testLayoutDataWithChromeProfiles() {
        let windows = [
            WindowInfo(
                bundleIdentifier: "com.google.Chrome",
                windowTitle: "Test",
                frame: CGRect(x: 0, y: 0, width: 1200, height: 800),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1,
                chromeProfile: "Profile 1"
            ),
            WindowInfo(
                bundleIdentifier: "com.google.Chrome",
                windowTitle: "Test 2",
                frame: CGRect(x: 100, y: 100, width: 1200, height: 800),
                isMinimized: false,
                isHidden: false,
                windowNumber: 2,
                chromeProfile: "Profile 2"
            )
        ]
        
        let layout = LayoutData(name: "Chrome Layout", windows: windows, dateCreated: Date())
        XCTAssertEqual(layout.windows.count, 2)
        XCTAssertEqual(layout.windows[0].chromeProfile, "Profile 1")
        XCTAssertEqual(layout.windows[1].chromeProfile, "Profile 2")
    }
}

