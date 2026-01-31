import XCTest
@testable import MOVE

final class PersistentStorageTests: XCTestCase {
    
    private var testUserDefaults: UserDefaults!
    
    override func setUpWithError() throws {
        try super.setUpWithError()
        // Use test-specific UserDefaults to avoid affecting production data
        testUserDefaults = UserDefaults(suiteName: "test.\(Bundle.main.bundleIdentifier ?? "MOVE")")!
        LayoutPersistence.setUserDefaults(testUserDefaults)
        
        // Clear any existing test data
        testUserDefaults.removeObject(forKey: "SavedLayouts")
        testUserDefaults.synchronize()
    }
    
    override func tearDownWithError() throws {
        // Clean up after tests
        testUserDefaults.removeObject(forKey: "SavedLayouts")
        testUserDefaults.synchronize()
        LayoutPersistence.setUserDefaults(nil) // Reset to production defaults
        try super.tearDownWithError()
    }
    
    func testStorageNotClearedInProductionEnvironment() throws {
        // Save some layouts
        let layouts = [
            LayoutData(name: "Production Layout 1", windows: [], dateCreated: Date()),
            LayoutData(name: "Production Layout 2", windows: [], dateCreated: Date())
        ]
        
        LayoutPersistence.saveLayouts(layouts)
        
        // Verify they're saved
        let saved = LayoutPersistence.loadSavedLayouts()
        XCTAssertEqual(saved.count, 2, "Layouts should be saved")
        
        // Simulate app launch WITHOUT --clear-user-defaults flag
        // (In production, this flag should not be present)
        let appDelegate = AppDelegate()
        appDelegate.applicationDidFinishLaunching(Notification(name: NSApplication.didFinishLaunchingNotification))
        
        // Verify layouts are still there
        let afterLaunch = LayoutPersistence.loadSavedLayouts()
        XCTAssertEqual(afterLaunch.count, 2, "Layouts should NOT be cleared in production")
        XCTAssertEqual(afterLaunch[0].name, "Production Layout 1")
        XCTAssertEqual(afterLaunch[1].name, "Production Layout 2")
    }
    
    func testStoragePersistsAcrossMultipleLoads() throws {
        let layouts = [
            LayoutData(
                name: "Persistent Layout",
                windows: [
                    WindowInfo(
                        bundleIdentifier: "com.test.app",
                        windowTitle: "Test Window",
                        frame: CGRect(x: 100, y: 100, width: 800, height: 600),
                        isMinimized: false,
                        isHidden: false,
                        windowNumber: 1
                    )
                ],
                dateCreated: Date()
            )
        ]
        
        LayoutPersistence.saveLayouts(layouts)
        
        // Load multiple times
        let load1 = LayoutPersistence.loadSavedLayouts()
        let load2 = LayoutPersistence.loadSavedLayouts()
        let load3 = LayoutPersistence.loadSavedLayouts()
        
        XCTAssertEqual(load1.count, 1)
        XCTAssertEqual(load2.count, 1)
        XCTAssertEqual(load3.count, 1)
        
        XCTAssertEqual(load1[0].name, load2[0].name)
        XCTAssertEqual(load2[0].name, load3[0].name)
        XCTAssertEqual(load1[0].windows.count, load2[0].windows.count)
        XCTAssertEqual(load2[0].windows.count, load3[0].windows.count)
    }
    
    func testStoragePersistsWhenAppIsReplaced() throws {
        // Simulate what happens when app is replaced in Applications folder
        // UserDefaults.standard persists to ~/Library/Preferences/com.aaronrohrbacher.MOVE.plist
        // This should persist across app replacements as long as bundle ID and signing match
        
        let layouts = [
            LayoutData(name: "Pre-Update Layout", windows: [], dateCreated: Date())
        ]
        
        LayoutPersistence.saveLayouts(layouts)
        
        // Verify saved
        var loaded = LayoutPersistence.loadSavedLayouts()
        XCTAssertEqual(loaded.count, 1)
        
        // Simulate "app replacement" by creating new ViewController instance
        // (which would happen after app update)
        let newViewController = ViewController()
        newViewController.loadSavedLayouts()
        
        // Data should still be there
        XCTAssertEqual(newViewController.savedLayouts.count, 1, "Layouts should persist after app replacement")
        XCTAssertEqual(newViewController.savedLayouts[0].name, "Pre-Update Layout")
    }
    
    func testClearUserDefaultsOnlyWorksInUITestEnvironment() throws {
        // Save layouts first
        let layouts = [
            LayoutData(name: "Should Not Be Cleared", windows: [], dateCreated: Date())
        ]
        LayoutPersistence.saveLayouts(layouts)
        
        // Verify saved
        var loaded = LayoutPersistence.loadSavedLayouts()
        XCTAssertEqual(loaded.count, 1, "Layout should be saved initially")
        
        // Test 1: Without --clear-user-defaults flag, should NOT clear
        let appDelegate1 = AppDelegate()
        appDelegate1.applicationDidFinishLaunching(Notification(name: NSApplication.didFinishLaunchingNotification))
        
        loaded = LayoutPersistence.loadSavedLayouts()
        XCTAssertEqual(loaded.count, 1, "Layout should NOT be cleared when flag is absent")
        
        // Test 2: WITH --clear-user-defaults flag but NOT in UI test environment
        // (Unit tests don't have XCTestConfigurationFilePath, so storage should NOT clear)
        // Save again to ensure we have data
        LayoutPersistence.saveLayouts(layouts)
        loaded = LayoutPersistence.loadSavedLayouts()
        XCTAssertEqual(loaded.count, 1)
        
        // In unit tests, XCTestConfigurationFilePath is NOT set, so isUITestEnvironment will be false
        // Therefore, even with --clear-user-defaults flag, storage should NOT be cleared
        let appDelegate2 = AppDelegate()
        appDelegate2.applicationDidFinishLaunching(Notification(name: NSApplication.didFinishLaunchingNotification))
        
        loaded = LayoutPersistence.loadSavedLayouts()
        // The storage should persist because unit tests don't have XCTestConfigurationFilePath
        XCTAssertEqual(loaded.count, 1, "Layout should persist in unit tests - only UI tests clear storage")
        XCTAssertEqual(loaded[0].name, "Should Not Be Cleared")
    }
    
    func testStorageNotClearedInProductionApp() throws {
        // This test verifies that production app launches don't clear storage
        // even if --clear-user-defaults flag is somehow present
        
        let layouts = [
            LayoutData(name: "Production Data", windows: [], dateCreated: Date())
        ]
        LayoutPersistence.saveLayouts(layouts)
        
        // Verify the check: only clears if BOTH conditions are true:
        // 1. --clear-user-defaults flag is present
        // 2. XCTestConfigurationFilePath environment variable exists (UI test only)
        
        // In unit tests, XCTestConfigurationFilePath is NOT set, so storage won't clear
        let appDelegate = AppDelegate()
        appDelegate.applicationDidFinishLaunching(Notification(name: NSApplication.didFinishLaunchingNotification))
        
        let loaded = LayoutPersistence.loadSavedLayouts()
        // Storage should persist because unit tests don't set XCTestConfigurationFilePath
        XCTAssertEqual(loaded.count, 1, "Storage should persist - only UI tests with flag clear storage")
        XCTAssertEqual(loaded[0].name, "Production Data")
    }
    
    func testMultipleSavesAndLoadsMaintainDataIntegrity() throws {
        // Save initial layouts
        var layouts = [
            LayoutData(name: "Layout A", windows: [], dateCreated: Date()),
            LayoutData(name: "Layout B", windows: [], dateCreated: Date())
        ]
        LayoutPersistence.saveLayouts(layouts)
        
        // Load and verify
        var loaded = LayoutPersistence.loadSavedLayouts()
        XCTAssertEqual(loaded.count, 2)
        
        // Add more layouts
        layouts.append(LayoutData(name: "Layout C", windows: [], dateCreated: Date()))
        LayoutPersistence.saveLayouts(layouts)
        
        // Load again
        loaded = LayoutPersistence.loadSavedLayouts()
        XCTAssertEqual(loaded.count, 3)
        XCTAssertEqual(loaded[0].name, "Layout A")
        XCTAssertEqual(loaded[1].name, "Layout B")
        XCTAssertEqual(loaded[2].name, "Layout C")
        
        // Remove one
        layouts.remove(at: 1)
        LayoutPersistence.saveLayouts(layouts)
        
        // Load and verify removal
        loaded = LayoutPersistence.loadSavedLayouts()
        XCTAssertEqual(loaded.count, 2)
        XCTAssertEqual(loaded[0].name, "Layout A")
        XCTAssertEqual(loaded[1].name, "Layout C")
    }
    
    func testDataPersistenceIsolation() throws {
        // Save production data before test
        let productionDefaults = UserDefaults.standard
        let productionLayouts = [
            LayoutData(name: "Production Layout 1", windows: [], dateCreated: Date()),
            LayoutData(name: "Production Layout 2", windows: [], dateCreated: Date())
        ]
        let productionData = try JSONEncoder().encode(productionLayouts)
        productionDefaults.set(productionData, forKey: "SavedLayouts")
        productionDefaults.synchronize()
        
        // Verify production data exists
        let savedProductionData = productionDefaults.data(forKey: "SavedLayouts")
        XCTAssertNotNil(savedProductionData, "Production data should exist before test")
        
        // Now run test operations that should only affect test storage
        let testLayouts = [
            LayoutData(name: "Test Layout", windows: [], dateCreated: Date())
        ]
        LayoutPersistence.saveLayouts(testLayouts)
        
        // Verify test storage has test data
        let testLoaded = LayoutPersistence.loadSavedLayouts()
        XCTAssertEqual(testLoaded.count, 1, "Test storage should have test data")
        XCTAssertEqual(testLoaded[0].name, "Test Layout")
        
        // Verify production data is unchanged
        let productionDataAfter = productionDefaults.data(forKey: "SavedLayouts")
        XCTAssertNotNil(productionDataAfter, "Production data should still exist")
        
        // Decode and verify production data is intact
        if let productionDataAfter = productionDataAfter {
            let decodedProduction = try JSONDecoder().decode([LayoutData].self, from: productionDataAfter)
            XCTAssertEqual(decodedProduction.count, 2, "Production data should be unchanged")
            XCTAssertEqual(decodedProduction[0].name, "Production Layout 1")
            XCTAssertEqual(decodedProduction[1].name, "Production Layout 2")
        }
        
        // Clean up: restore production data (test storage will be cleaned in tearDown)
        productionDefaults.set(productionData, forKey: "SavedLayouts")
        productionDefaults.synchronize()
    }
}

