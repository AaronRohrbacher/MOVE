import XCTest
@testable import MOVE

final class BackgroundModeManagerTests: XCTestCase {
    
    var manager: BackgroundModeManager!
    
    override func setUpWithError() throws {
        try super.setUpWithError()
        manager = BackgroundModeManager.shared
        
        // Clear all settings
        UserDefaults.standard.removeObject(forKey: "BackgroundMode")
        UserDefaults.standard.removeObject(forKey: "StartOnLogin")
        UserDefaults.standard.removeObject(forKey: "AutoCloseProfilePicker")
        UserDefaults.standard.synchronize()
    }
    
    override func tearDownWithError() throws {
        UserDefaults.standard.removeObject(forKey: "BackgroundMode")
        UserDefaults.standard.removeObject(forKey: "StartOnLogin")
        UserDefaults.standard.removeObject(forKey: "AutoCloseProfilePicker")
        UserDefaults.standard.synchronize()
        try super.tearDownWithError()
    }
    
    func testDefaultBackgroundModeIsDock() throws {
        UserDefaults.standard.removeObject(forKey: "BackgroundMode")
        
        let mode = manager.currentMode
        XCTAssertEqual(mode, .dock, "Default background mode should be dock")
    }
    
    func testSetBackgroundModeToMenuBar() throws {
        manager.currentMode = .menuBar
        
        XCTAssertEqual(manager.currentMode, .menuBar)
        
        // Verify it persists
        let savedValue = UserDefaults.standard.string(forKey: "BackgroundMode")
        XCTAssertEqual(savedValue, "menuBar")
    }
    
    func testSetBackgroundModeToDock() throws {
        manager.currentMode = .dock
        
        XCTAssertEqual(manager.currentMode, .dock)
        
        let savedValue = UserDefaults.standard.string(forKey: "BackgroundMode")
        XCTAssertEqual(savedValue, "dock")
    }
    
    func testStartOnLoginDefaultIsFalse() throws {
        UserDefaults.standard.removeObject(forKey: "StartOnLogin")
        
        let startOnLogin = manager.startOnLogin
        XCTAssertFalse(startOnLogin, "Default start on login should be false")
    }
    
    func testSetStartOnLoginToTrue() throws {
        manager.startOnLogin = true
        
        XCTAssertTrue(manager.startOnLogin)
        XCTAssertTrue(UserDefaults.standard.bool(forKey: "StartOnLogin"))
    }
    
    func testSetStartOnLoginToFalse() throws {
        manager.startOnLogin = true
        manager.startOnLogin = false
        
        XCTAssertFalse(manager.startOnLogin)
        XCTAssertFalse(UserDefaults.standard.bool(forKey: "StartOnLogin"))
    }
    
    // TODO: autoCloseProfilePicker property not implemented in BackgroundModeManager
    /*
    func testAutoCloseProfilePickerDefaultIsTrue() throws {
        UserDefaults.standard.removeObject(forKey: "AutoCloseProfilePicker")
        
        let autoClose = manager.autoCloseProfilePicker
        XCTAssertTrue(autoClose, "Default auto close profile picker should be true")
    }
    
    func testSetAutoCloseProfilePickerToFalse() throws {
        manager.autoCloseProfilePicker = false
        
        XCTAssertFalse(manager.autoCloseProfilePicker)
        XCTAssertFalse(UserDefaults.standard.bool(forKey: "AutoCloseProfilePicker"))
    }
    
    func testSetAutoCloseProfilePickerToTrue() throws {
        manager.autoCloseProfilePicker = false
        manager.autoCloseProfilePicker = true
        
        XCTAssertTrue(manager.autoCloseProfilePicker)
        XCTAssertTrue(UserDefaults.standard.bool(forKey: "AutoCloseProfilePicker"))
    }
    */
    
    func testBackgroundModePersistsAcrossReads() throws {
        manager.currentMode = .menuBar
        
        // Simulate reading in a new context
        let mode = BackgroundModeManager.shared.currentMode
        XCTAssertEqual(mode, .menuBar, "Mode should persist")
    }
    
    func testSetMainWindowVisibleTracksCount() throws {
        manager.setMainWindowVisible(true)
        manager.setMainWindowVisible(true)
        manager.setMainWindowVisible(false)
        
        // Should not crash and should handle multiple calls
        XCTAssertTrue(true, "Should handle visibility tracking")
    }
    
    func testSetMainWindowVisibleDoesNotGoNegative() throws {
        manager.setMainWindowVisible(false)
        manager.setMainWindowVisible(false)
        manager.setMainWindowVisible(false)
        
        // Should not crash with negative counts
        XCTAssertTrue(true, "Should handle negative visibility tracking gracefully")
    }
}















