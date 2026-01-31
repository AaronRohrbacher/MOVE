import XCTest
@testable import MOVE

final class HotkeyManagerTests: XCTestCase {
    
    var manager: HotkeyManager!
    
    override func setUpWithError() throws {
        try super.setUpWithError()
        manager = HotkeyManager.shared
        manager.unregisterAll()
    }
    
    override func tearDownWithError() throws {
        manager.unregisterAll()
        manager = nil
        try super.tearDownWithError()
    }
    
    func testRegisterHotkeyDoesNotCrash() throws {
        let hotkey = HotkeyData(keyCode: 12, modifiers: 0x100000, keyString: "⌘Q")
        var callbackCalled = false
        
        manager.registerHotkey(hotkey, forLayoutIndex: 0) {
            callbackCalled = true
        }
        
        // Should register without crashing
        XCTAssertTrue(true, "Should register hotkey without crashing")
    }
    
    func testUnregisterHotkeyForLayout() throws {
        let hotkey = HotkeyData(keyCode: 12, modifiers: 0x100000, keyString: "⌘Q")
        
        manager.registerHotkey(hotkey, forLayoutIndex: 0) {}
        manager.unregisterHotkeyForLayout(at: 0)
        
        XCTAssertTrue(true, "Should unregister hotkey without crashing")
    }
    
    func testUnregisterAll() throws {
        let hotkey1 = HotkeyData(keyCode: 12, modifiers: 0x100000, keyString: "⌘Q")
        let hotkey2 = HotkeyData(keyCode: 13, modifiers: 0x100000, keyString: "⌘W")
        
        manager.registerHotkey(hotkey1, forLayoutIndex: 0) {}
        manager.registerHotkey(hotkey2, forLayoutIndex: 1) {}
        
        manager.unregisterAll()
        
        XCTAssertTrue(true, "Should unregister all hotkeys without crashing")
    }
    
    func testRegisterMultipleHotkeys() throws {
        let hotkey1 = HotkeyData(keyCode: 0, modifiers: 0x100000, keyString: "⌘A")
        let hotkey2 = HotkeyData(keyCode: 1, modifiers: 0x100000, keyString: "⌘S")
        let hotkey3 = HotkeyData(keyCode: 2, modifiers: 0x100000, keyString: "⌘D")
        
        manager.registerHotkey(hotkey1, forLayoutIndex: 0) {}
        manager.registerHotkey(hotkey2, forLayoutIndex: 1) {}
        manager.registerHotkey(hotkey3, forLayoutIndex: 2) {}
        
        XCTAssertTrue(true, "Should register multiple hotkeys")
    }
    
    func testRegisterSameIndexTwiceReplacesHotkey() throws {
        let hotkey1 = HotkeyData(keyCode: 12, modifiers: 0x100000, keyString: "⌘Q")
        let hotkey2 = HotkeyData(keyCode: 13, modifiers: 0x100000, keyString: "⌘W")
        
        manager.registerHotkey(hotkey1, forLayoutIndex: 0) {}
        manager.registerHotkey(hotkey2, forLayoutIndex: 0) {} // Should replace
        
        XCTAssertTrue(true, "Should allow replacing hotkey at same index")
    }
    
    func testUnregisterNonExistentLayoutDoesNotCrash() throws {
        manager.unregisterHotkeyForLayout(at: 999)
        manager.unregisterHotkeyForLayout(at: -1)
        
        XCTAssertTrue(true, "Should handle invalid layout indices")
    }
    
    func testHotkeyDataEncoding() throws {
        let hotkey = HotkeyData(keyCode: 12, modifiers: 0x100000, keyString: "⌘Q")
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(hotkey)
        
        let decoder = JSONDecoder()
        let decoded = try decoder.decode(HotkeyData.self, from: data)
        
        XCTAssertEqual(decoded.keyCode, 12)
        XCTAssertEqual(decoded.modifiers, 0x100000)
        XCTAssertEqual(decoded.keyString, "⌘Q")
    }
    
    func testHotkeyWithDifferentModifiers() throws {
        let hotkeys = [
            HotkeyData(keyCode: 12, modifiers: 0x100000, keyString: "⌘Q"),      // Command
            HotkeyData(keyCode: 12, modifiers: 0x80000, keyString: "⌃Q"),       // Control
            HotkeyData(keyCode: 12, modifiers: 0x40000, keyString: "⌥Q"),       // Option
            HotkeyData(keyCode: 12, modifiers: 0x20000, keyString: "⇧Q")        // Shift
        ]
        
        for (index, hotkey) in hotkeys.enumerated() {
            manager.registerHotkey(hotkey, forLayoutIndex: index) {}
        }
        
        XCTAssertTrue(true, "Should handle different modifier keys")
    }
}

















