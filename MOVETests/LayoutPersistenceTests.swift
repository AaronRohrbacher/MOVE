import XCTest
@testable import MOVE

final class LayoutPersistenceTests: XCTestCase {
    
    private var testUserDefaults: UserDefaults!
    
    override func setUpWithError() throws {
        try super.setUpWithError()
        // Use test-specific UserDefaults to avoid affecting production data
        testUserDefaults = UserDefaults(suiteName: "test.\(Bundle.main.bundleIdentifier ?? "MOVE")")!
        LayoutPersistence.setUserDefaults(testUserDefaults)
    }
    
    override func tearDownWithError() throws {
        // Clean up after tests
        testUserDefaults.removeObject(forKey: "SavedLayouts")
        testUserDefaults.synchronize()
        LayoutPersistence.setUserDefaults(nil) // Reset to production defaults
        try super.tearDownWithError()
    }
    
    func testSaveLayoutsWritesToUserDefaults() throws {
        let layouts = [
            LayoutData(name: "Test 1", windows: [], dateCreated: Date()),
            LayoutData(name: "Test 2", windows: [], dateCreated: Date())
        ]
        
        LayoutPersistence.saveLayouts(layouts)
        
        let data = UserDefaults.standard.data(forKey: "SavedLayouts")
        XCTAssertNotNil(data, "Should write data to UserDefaults")
        XCTAssertFalse(data!.isEmpty, "Data should not be empty")
    }
    
    func testLoadLayoutsReadsFromUserDefaults() throws {
        let originalLayouts = [
            LayoutData(name: "Load Test", windows: [], dateCreated: Date())
        ]
        
        LayoutPersistence.saveLayouts(originalLayouts)
        let loadedLayouts = LayoutPersistence.loadSavedLayouts()
        
        XCTAssertEqual(loadedLayouts.count, 1)
        XCTAssertEqual(loadedLayouts.first?.name, "Load Test")
    }
    
    func testSaveAndLoadPreservesAllData() throws {
        let window = WindowInfo(
            bundleIdentifier: "com.test.app",
            windowTitle: "Test Window",
            frame: CGRect(x: 100, y: 200, width: 800, height: 600),
            isMinimized: true,
            isHidden: false,
            windowNumber: 12345,
            windowIndex: 2,
            chromeProfile: "Work"
        )
        
        let hotkey = HotkeyData(keyCode: 12, modifiers: 0x100000, keyString: "⌘Q")
        
        var layout = LayoutData(
            name: "Complex Layout",
            windows: [window],
            dateCreated: Date()
        )
        layout.hotkey = hotkey
        
        LayoutPersistence.saveLayouts([layout])
        let loaded = LayoutPersistence.loadSavedLayouts()
        
        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded.first?.name, "Complex Layout")
        XCTAssertEqual(loaded.first?.windows.count, 1)
        XCTAssertEqual(loaded.first?.windows.first?.bundleIdentifier, "com.test.app")
        XCTAssertEqual(loaded.first?.windows.first?.windowTitle, "Test Window")
        XCTAssertEqual(loaded.first?.windows.first?.isMinimized, true)
        XCTAssertEqual(loaded.first?.windows.first?.windowIndex, 2)
        XCTAssertEqual(loaded.first?.windows.first?.chromeProfile, "Work")
        XCTAssertNotNil(loaded.first?.hotkey)
        XCTAssertEqual(loaded.first?.hotkey?.keyString, "⌘Q")
        XCTAssertEqual(loaded.first?.hotkey?.keyCode, 12)
    }
    
    func testLoadLayoutsWithCorruptedDataReturnsEmpty() throws {
        let corruptData = "invalid json".data(using: .utf8)!
        UserDefaults.standard.set(corruptData, forKey: "SavedLayouts")
        UserDefaults.standard.synchronize()
        
        let layouts = LayoutPersistence.loadSavedLayouts()
        
        XCTAssertEqual(layouts.count, 0, "Should return empty array for corrupted data")
        // Corrupted data is not automatically cleared, just returns empty
    }
    
    func testLoadLayoutsWithNoDataReturnsEmpty() throws {
        UserDefaults.standard.removeObject(forKey: "SavedLayouts")
        
        let layouts = LayoutPersistence.loadSavedLayouts()
        
        XCTAssertEqual(layouts.count, 0, "Should return empty array when no data")
    }
    
    func testSaveEmptyArrayClearsData() throws {
        // First save some data
        LayoutPersistence.saveLayouts([LayoutData(name: "Test", windows: [], dateCreated: Date())])
        XCTAssertNotNil(UserDefaults.standard.data(forKey: "SavedLayouts"))
        
        // Then save empty array
        LayoutPersistence.saveLayouts([])
        
        let loaded = LayoutPersistence.loadSavedLayouts()
        XCTAssertEqual(loaded.count, 0, "Should handle empty array")
    }
    
    func testDatePreservation() throws {
        let now = Date()
        let layout = LayoutData(name: "Date Test", windows: [], dateCreated: now)
        
        LayoutPersistence.saveLayouts([layout])
        let loaded = LayoutPersistence.loadSavedLayouts()
        
        if let loadedDate = loaded.first?.dateCreated {
            XCTAssertEqual(loadedDate.timeIntervalSince1970, 
                          now.timeIntervalSince1970, 
                          accuracy: 1.0, 
                          "Date should be preserved")
        } else {
            XCTFail("Should have loaded date")
        }
    }
    
    func testMultipleLayoutsPreserveOrder() throws {
        let layouts = [
            LayoutData(name: "First", windows: [], dateCreated: Date()),
            LayoutData(name: "Second", windows: [], dateCreated: Date()),
            LayoutData(name: "Third", windows: [], dateCreated: Date())
        ]
        
        LayoutPersistence.saveLayouts(layouts)
        let loaded = LayoutPersistence.loadSavedLayouts()
        
        XCTAssertEqual(loaded.count, 3)
        XCTAssertEqual(loaded[0].name, "First")
        XCTAssertEqual(loaded[1].name, "Second")
        XCTAssertEqual(loaded[2].name, "Third")
    }
    
    func testSaveLayoutsHandlesSpecialCharacters() throws {
        let layout = LayoutData(
            name: "Test with émojis 🎉 and spëcial çhars",
            windows: [],
            dateCreated: Date()
        )
        
        LayoutPersistence.saveLayouts([layout])
        let loaded = LayoutPersistence.loadSavedLayouts()
        
        XCTAssertEqual(loaded.first?.name, "Test with émojis 🎉 and spëcial çhars")
    }
}

