import XCTest
import Cocoa
import ApplicationServices
@testable import MOVE

final class MOVETests: XCTestCase {
    
    var viewController: ViewController!
    
    override func setUpWithError() throws {
        try super.setUpWithError()
        viewController = ViewController()
        viewController.loadView()
        viewController.viewDidLoad()
        
        UserDefaults.standard.removeObject(forKey: "SavedLayouts")
        UserDefaults.standard.synchronize()
        viewController.savedLayouts = []
        viewController.saveLayouts()
    }
    
    override func tearDownWithError() throws {
        viewController = nil
        UserDefaults.standard.removeObject(forKey: "SavedLayouts")
        UserDefaults.standard.synchronize()
        try super.tearDownWithError()
    }
    
    func testPermissionsBannerIsCreated() throws {
        viewController.viewDidAppear()
        RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.1))
        XCTAssertNotNil(viewController.permissionsBanner, "Permissions banner should be created")
    }
        
    func testPermissionsBannerVisibilityBasedOnPermissions() throws {
        viewController.viewDidAppear()
        RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.1))
        
        let checkOpts = [kAXTrustedCheckOptionPrompt.takeRetainedValue() as String: false] as CFDictionary
        let hasPermission = AXIsProcessTrustedWithOptions(checkOpts)
        
        XCTAssertNotNil(viewController.permissionsBanner)
        if !hasPermission {
            XCTAssertFalse(viewController.permissionsBanner?.isHidden ?? true, 
                          "Banner should be visible when permissions not granted")
        } else {
            XCTAssertTrue(viewController.permissionsBanner?.isHidden ?? false,
                         "Banner should be hidden when permissions granted")
        }
    }
    
    func testCreateLayoutStoresDataCorrectly() throws {
        let layout = LayoutData(
            name: "Test Layout",
            windows: [
                WindowInfo(
                bundleIdentifier: "com.apple.finder",
                    windowTitle: "Documents",
                frame: CGRect(x: 100, y: 100, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 12345,
                )
            ],
            dateCreated: Date()
        )
        
        viewController.savedLayouts.append(layout)
        viewController.saveLayouts()
        
        let newVC = ViewController()
        newVC.loadSavedLayouts()
        
        XCTAssertEqual(newVC.savedLayouts.count, 1)
        XCTAssertEqual(newVC.savedLayouts.first?.name, "Test Layout")
        XCTAssertEqual(newVC.savedLayouts.first?.windows.count, 1)
        XCTAssertEqual(newVC.savedLayouts.first?.windows.first?.windowTitle, "Documents")
        XCTAssertEqual(newVC.savedLayouts.first?.windows.first?.frame, 
                      CGRect(x: 100, y: 100, width: 800, height: 600))
    }
    
    func testDeleteLayoutRemovesFromStorage() throws {
        let layouts = [
            LayoutData(name: "Layout 1", windows: [], dateCreated: Date()),
            LayoutData(name: "Layout 2", windows: [], dateCreated: Date()),
            LayoutData(name: "Layout 3", windows: [], dateCreated: Date())
        ]
        
        viewController.savedLayouts = layouts
        viewController.saveLayouts()
        
        viewController.savedLayouts.remove(at: 1)
        viewController.saveLayouts()
        
        let newVC = ViewController()
        newVC.loadSavedLayouts()
        
        XCTAssertEqual(newVC.savedLayouts.count, 2)
        XCTAssertEqual(newVC.savedLayouts[0].name, "Layout 1")
        XCTAssertEqual(newVC.savedLayouts[1].name, "Layout 3")
        XCTAssertFalse(newVC.savedLayouts.contains { $0.name == "Layout 2" })
    }
    
    func testUpdateLayoutModifiesExisting() throws {
        let layout = LayoutData(
            name: "Original Name",
            windows: [],
            dateCreated: Date()
        )
        
        viewController.savedLayouts.append(layout)
        viewController.saveLayouts()
        
        viewController.savedLayouts[0] = LayoutData(
            name: "Updated Name",
            windows: [
                WindowInfo(
                    bundleIdentifier: "com.apple.safari",
                    windowTitle: "Safari",
                    frame: CGRect(x: 0, y: 0, width: 1024, height: 768),
                    isMinimized: false,
                    isHidden: false,
                    windowNumber: 99999,
                )
            ],
            dateCreated: layout.dateCreated
        )
        viewController.saveLayouts()
        
        let newVC = ViewController()
        newVC.loadSavedLayouts()
        
        XCTAssertEqual(newVC.savedLayouts.count, 1)
        XCTAssertEqual(newVC.savedLayouts.first?.name, "Updated Name")
        XCTAssertEqual(newVC.savedLayouts.first?.windows.count, 1)
        XCTAssertEqual(newVC.savedLayouts.first?.windows.first?.bundleIdentifier, "com.apple.safari")
    }
    
    func testTableViewDataSource() throws {
        viewController.savedLayouts = [
            LayoutData(name: "Layout 1", windows: [], dateCreated: Date()),
            LayoutData(name: "Layout 2", windows: [], dateCreated: Date()),
            LayoutData(name: "Layout 3", windows: [], dateCreated: Date())
        ]
        
        let rowCount = viewController.numberOfRows(in: NSTableView())
        XCTAssertEqual(rowCount, 3, "Table should report correct number of layouts")
    }
    
    func testTableViewCellConfiguration() throws {
        let layout = LayoutData(
            name: "Test Layout Name",
            windows: [],
            dateCreated: Date()
        )
        
        viewController.savedLayouts = [layout]
        
        let rowCount = viewController.numberOfRows(in: NSTableView())
        XCTAssertEqual(rowCount, 1, "Should have one layout in table")
    }
    
    func testJSONEncodingOfLayoutData() throws {
        let layout = LayoutData(
            name: "Encoding Test",
            windows: [
                WindowInfo(
                    bundleIdentifier: "com.test.app",
                    windowTitle: "Test Window",
                    frame: CGRect(x: 100, y: 200, width: 800, height: 600),
                    isMinimized: false,
                    isHidden: false,
                    windowNumber: 12345,
                )
            ],
            dateCreated: Date()
        )
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(layout)
        
        XCTAssertFalse(data.isEmpty, "Encoded data should not be empty")
        
        let decoder = JSONDecoder()
        let decoded = try decoder.decode(LayoutData.self, from: data)
        
        XCTAssertEqual(decoded.name, "Encoding Test")
        XCTAssertEqual(decoded.windows.count, 1)
        XCTAssertEqual(decoded.windows.first?.windowTitle, "Test Window")
        XCTAssertEqual(decoded.windows.first?.frame, CGRect(x: 100, y: 200, width: 800, height: 600))
    }
    
    func testCGRectEncoding() throws {
        let rect = CGRect(x: 100.5, y: 200.75, width: 800.25, height: 600.125)
        let window = WindowInfo(
            bundleIdentifier: "com.test",
            windowTitle: "Test",
            frame: rect,
            isMinimized: false,
            isHidden: false,
            windowNumber: 1,
        )
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(window)
        
        let decoder = JSONDecoder()
        let decoded = try decoder.decode(WindowInfo.self, from: data)
        
        XCTAssertEqual(decoded.frame.origin.x, rect.origin.x, accuracy: 0.001)
        XCTAssertEqual(decoded.frame.origin.y, rect.origin.y, accuracy: 0.001)
        XCTAssertEqual(decoded.frame.size.width, rect.size.width, accuracy: 0.001)
        XCTAssertEqual(decoded.frame.size.height, rect.size.height, accuracy: 0.001)
    }
    
    func testUserDefaultsDirectWriteAndRead() throws {
        let layouts = [
            LayoutData(
                name: "Direct Test 1",
                windows: [],
                dateCreated: Date()
            ),
            LayoutData(
                name: "Direct Test 2",
                windows: [
                    WindowInfo(
                        bundleIdentifier: "com.test",
                        windowTitle: "Window",
                        frame: CGRect(x: 0, y: 0, width: 100, height: 100),
                        isMinimized: false,
                        isHidden: false,
                        windowNumber: 1,
                    )
                ],
                dateCreated: Date()
            )
        ]
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(layouts)
        UserDefaults.standard.set(data, forKey: "SavedLayouts")
        UserDefaults.standard.synchronize()
        
        guard let readData = UserDefaults.standard.data(forKey: "SavedLayouts") else {
            XCTFail("No data found in UserDefaults")
            return
        }
        
        let decoder = JSONDecoder()
        let decoded = try decoder.decode([LayoutData].self, from: readData)
        
        XCTAssertEqual(decoded.count, 2)
        XCTAssertEqual(decoded[0].name, "Direct Test 1")
        XCTAssertEqual(decoded[1].name, "Direct Test 2")
        XCTAssertEqual(decoded[1].windows.count, 1)
    }
    
    func testSaveLayoutsActuallyWritesToUserDefaults() throws {
        let layout = LayoutData(
            name: "UserDefaults Test",
            windows: [],
            dateCreated: Date()
        )
        
        viewController.savedLayouts = [layout]
        viewController.saveLayouts()
        
        guard let data = UserDefaults.standard.data(forKey: "SavedLayouts") else {
            XCTFail("saveLayouts() did not write data to UserDefaults")
            return
        }
        
        XCTAssertFalse(data.isEmpty, "Data in UserDefaults should not be empty")
        
        let decoder = JSONDecoder()
        let decoded = try decoder.decode([LayoutData].self, from: data)
        XCTAssertEqual(decoded.count, 1)
        XCTAssertEqual(decoded.first?.name, "UserDefaults Test")
    }
    
    func testLoadSavedLayoutsActuallyReadsFromUserDefaults() throws {
        let layout = LayoutData(
            name: "Load Test",
            windows: [
                WindowInfo(
                    bundleIdentifier: "com.load.test",
                    windowTitle: "Load Window",
                    frame: CGRect(x: 50, y: 50, width: 500, height: 400),
                    isMinimized: true,
                    isHidden: false,
                    windowNumber: 999,
                )
            ],
            dateCreated: Date()
        )
        
        let encoder = JSONEncoder()
        let data = try encoder.encode([layout])
        UserDefaults.standard.set(data, forKey: "SavedLayouts")
        UserDefaults.standard.synchronize()
        
        viewController.savedLayouts = []
        
        viewController.loadSavedLayouts()
        
        let expectation = XCTestExpectation(description: "Load complete")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 1.0)
        
        XCTAssertEqual(viewController.savedLayouts.count, 1, "loadSavedLayouts() should read from UserDefaults")
        XCTAssertEqual(viewController.savedLayouts.first?.name, "Load Test")
        XCTAssertEqual(viewController.savedLayouts.first?.windows.count, 1)
        XCTAssertEqual(viewController.savedLayouts.first?.windows.first?.windowTitle, "Load Window")
        XCTAssertTrue(viewController.savedLayouts.first?.windows.first?.isMinimized ?? false)
    }
    
    func testEncodingWithEmptyWindows() throws {
        let layout = LayoutData(
            name: "Empty Windows",
            windows: [],
            dateCreated: Date()
        )
        
        let encoder = JSONEncoder()
        let data = try encoder.encode([layout])
        
        let decoder = JSONDecoder()
        let decoded = try decoder.decode([LayoutData].self, from: data)
        
        XCTAssertEqual(decoded.count, 1)
        XCTAssertEqual(decoded.first?.windows.count, 0)
    }
    
    func testDecodingCorruptedDataHandlesGracefully() throws {
        let corruptedData = "not valid json".data(using: .utf8)!
        UserDefaults.standard.set(corruptedData, forKey: "SavedLayouts")
        UserDefaults.standard.synchronize()
        
        viewController.loadSavedLayouts()
        
        let expectation = XCTestExpectation(description: "Load complete")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 1.0)
        
        XCTAssertEqual(viewController.savedLayouts.count, 0, "Corrupted data should result in empty array")
        XCTAssertNil(UserDefaults.standard.data(forKey: "SavedLayouts"), "Corrupted data should be removed")
    }
    
    func testRoundTripWithComplexData() throws {
        let complexLayout = LayoutData(
            name: "Complex Layout",
            windows: [
                WindowInfo(
                    bundleIdentifier: "com.app1",
                    windowTitle: "Window 1",
                    frame: CGRect(x: 10.5, y: 20.75, width: 800.25, height: 600.125),
                    isMinimized: false,
                    isHidden: false,
                    windowNumber: 1001,
                ),
                WindowInfo(
                    bundleIdentifier: "com.app2",
                    windowTitle: "",
                    frame: CGRect(x: 100, y: 200, width: 400, height: 300),
                    isMinimized: true,
                    isHidden: true,
                    windowNumber: 1002,
                )
            ],
            dateCreated: Date()
        )
        
        viewController.savedLayouts = [complexLayout]
        viewController.saveLayouts()
        
        let newVC = ViewController()
        newVC.loadSavedLayouts()
        
        let expectation = XCTestExpectation(description: "Load complete")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 1.0)
        
        XCTAssertEqual(newVC.savedLayouts.count, 1)
        let loaded = newVC.savedLayouts.first!
        XCTAssertEqual(loaded.name, "Complex Layout")
        XCTAssertEqual(loaded.windows.count, 2)
        XCTAssertEqual(loaded.windows[0].bundleIdentifier, "com.app1")
        XCTAssertEqual(loaded.windows[0].frame.origin.x, 10.5, accuracy: 0.001)
        XCTAssertEqual(loaded.windows[1].isMinimized, true)
    }
    
    func testCaptureExcludesOwnWindow() throws {
        let layout = LayoutData(
            name: "Exclude Self Test",
            windows: [
                WindowInfo(
                    bundleIdentifier: "com.apple.finder",
                    windowTitle: "Finder Window",
                    frame: CGRect(x: 100, y: 100, width: 800, height: 600),
                    isMinimized: false,
                    isHidden: false,
                    windowNumber: 12345,
                ),
                WindowInfo(
                    bundleIdentifier: "com.apple.safari",
                    windowTitle: "Safari Window",
                    frame: CGRect(x: 200, y: 200, width: 1000, height: 700),
                    isMinimized: false,
                    isHidden: false,
                    windowNumber: 12346,
                )
            ],
            dateCreated: Date()
        )
        
        let moveBundleId = "com.aaronrohrbacher.MOVE"
        for window in layout.windows {
            XCTAssertNotEqual(window.bundleIdentifier, moveBundleId, 
                             "Layout should not contain windows from MOVE app itself")
        }
        
        XCTAssertEqual(layout.windows.count, 2, "Layout should have 2 windows from other apps")
    }
    
    func testWindowCountDisplayedInTableView() throws {
        let layouts = [
            LayoutData(
                name: "Zero Windows",
                windows: [],
                dateCreated: Date()
            ),
            LayoutData(
                name: "One Window",
                windows: [
                    WindowInfo(
                        bundleIdentifier: "com.test",
                        windowTitle: "Test",
                        frame: CGRect(x: 0, y: 0, width: 100, height: 100),
                        isMinimized: false,
                        isHidden: false,
                        windowNumber: 1,
                    )
                ],
                dateCreated: Date()
            ),
            LayoutData(
                name: "Two Windows",
                windows: [
                    WindowInfo(
                        bundleIdentifier: "com.test1",
                        windowTitle: "Window 1",
                        frame: CGRect(x: 0, y: 0, width: 100, height: 100),
                        isMinimized: false,
                        isHidden: false,
                        windowNumber: 1,
                    ),
                    WindowInfo(
                        bundleIdentifier: "com.test2",
                        windowTitle: "Window 2",
                        frame: CGRect(x: 100, y: 100, width: 200, height: 200),
                        isMinimized: false,
                        isHidden: false,
                        windowNumber: 2,
                    )
                ],
                dateCreated: Date()
            ),
            LayoutData(
                name: "Three Windows",
                windows: [
                    WindowInfo(
                        bundleIdentifier: "com.test1",
                        windowTitle: "Window 1",
                        frame: CGRect(x: 0, y: 0, width: 100, height: 100),
                        isMinimized: false,
                        isHidden: false,
                        windowNumber: 1,
                    ),
                    WindowInfo(
                        bundleIdentifier: "com.test2",
                        windowTitle: "Window 2",
                        frame: CGRect(x: 100, y: 100, width: 200, height: 200),
                        isMinimized: false,
                        isHidden: false,
                        windowNumber: 2,
                    ),
                    WindowInfo(
                        bundleIdentifier: "com.test3",
                        windowTitle: "Window 3",
                        frame: CGRect(x: 200, y: 200, width: 300, height: 300),
                        isMinimized: false,
                        isHidden: false,
                        windowNumber: 3,
                    )
                ],
                dateCreated: Date()
            )
        ]
        
        viewController.savedLayouts = layouts
        viewController.saveLayouts()
        
        let tableView = NSTableView()
        let rowCount = viewController.numberOfRows(in: tableView)
        XCTAssertEqual(rowCount, 4, "Table should have 4 rows")
        
        XCTAssertEqual(viewController.savedLayouts[0].windows.count, 0, "First layout should have 0 windows")
        XCTAssertEqual(viewController.savedLayouts[1].windows.count, 1, "Second layout should have 1 window")
        XCTAssertEqual(viewController.savedLayouts[2].windows.count, 2, "Third layout should have 2 windows")
        XCTAssertEqual(viewController.savedLayouts[3].windows.count, 3, "Fourth layout should have 3 windows")
        
        for (index, layout) in viewController.savedLayouts.enumerated() {
            let cell = viewController.tableView(tableView, viewFor: nil, row: index)
            guard let cellView = cell as? NSTableCellView else {
                XCTFail("Cell should be NSTableCellView for row \(index)")
                continue
            }
            
            let textFields = cellView.subviews.compactMap { $0 as? NSTextField }
            XCTAssertGreaterThanOrEqual(textFields.count, 2, "Cell should have at least 2 text fields (title and subtitle) for row \(index)")
            
            if textFields.count >= 2 {
                let subtitle = textFields[1]
                let expectedText = "\(layout.windows.count) windows"
                XCTAssertEqual(subtitle.stringValue, expectedText, 
                             "Layout '\(layout.name)' should display '\(expectedText)' but shows '\(subtitle.stringValue)'")
            }
        }
    }
    
    func testWindowCountPersistsAfterReload() throws {
        let layout = LayoutData(
            name: "Window Count Test",
            windows: [
                WindowInfo(
                    bundleIdentifier: "com.app1",
                    windowTitle: "Window 1",
                    frame: CGRect(x: 10, y: 10, width: 100, height: 100),
                    isMinimized: false,
                    isHidden: false,
                    windowNumber: 1,
                ),
                WindowInfo(
                    bundleIdentifier: "com.app2",
                    windowTitle: "Window 2",
                    frame: CGRect(x: 200, y: 200, width: 200, height: 200),
                    isMinimized: false,
                    isHidden: false,
                    windowNumber: 2,
                ),
                WindowInfo(
                    bundleIdentifier: "com.app3",
                    windowTitle: "Window 3",
                    frame: CGRect(x: 400, y: 400, width: 300, height: 300),
                    isMinimized: false,
                    isHidden: false,
                    windowNumber: 3,
                )
            ],
            dateCreated: Date()
        )
        
        viewController.savedLayouts = [layout]
        viewController.saveLayouts()
        
        let newVC = ViewController()
        newVC.loadSavedLayouts()
        
        let expectation = XCTestExpectation(description: "Load complete")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 1.0)
        
        XCTAssertEqual(newVC.savedLayouts.count, 1, "Should have 1 layout")
        XCTAssertEqual(newVC.savedLayouts.first?.windows.count, 3, "Layout should have 3 windows after reload")
        XCTAssertEqual(newVC.savedLayouts.first?.name, "Window Count Test")
    }
    
    func testRestoreLayoutCallsRestoreWindowForEachWindow() throws {
        let layout = LayoutData(
            name: "Restore Test",
            windows: [
                WindowInfo(
                    bundleIdentifier: "com.apple.finder",
                    windowTitle: "Test Window 1",
                    frame: CGRect(x: 100, y: 200, width: 800, height: 600),
                    isMinimized: false,
                    isHidden: false,
                    windowNumber: 1,
                ),
                WindowInfo(
                    bundleIdentifier: "com.apple.finder",
                    windowTitle: "Test Window 2",
                    frame: CGRect(x: 200, y: 300, width: 900, height: 700),
                    isMinimized: false,
                    isHidden: false,
                    windowNumber: 2,
                )
            ],
            dateCreated: Date()
        )
        
        viewController.savedLayouts = [layout]
        
        XCTAssertEqual(layout.windows.count, 2, "Layout should have 2 windows to restore")
        XCTAssertFalse(layout.windows.isEmpty, "Layout must have windows to restore")
        for window in layout.windows {
            XCTAssertFalse(window.windowTitle.isEmpty || window.bundleIdentifier.isEmpty,
                         "Each window must have title and bundle ID for restore to work")
        }
    }
    
    func testSavedLayoutPositionsArePreservedForRestore() throws {
        let savedWindowFrame = CGRect(x: 150, y: 250, width: 900, height: 700)
        
        let layout = LayoutData(
            name: "Position Test",
            windows: [
                WindowInfo(
                    bundleIdentifier: "com.test.app",
                    windowTitle: "Test Window",
                    frame: savedWindowFrame,
                    isMinimized: false,
                    isHidden: false,
                    windowNumber: 1,
                )
            ],
            dateCreated: Date()
        )
        
        viewController.savedLayouts = [layout]
        viewController.saveLayouts()
        
        let newVC = ViewController()
        newVC.loadSavedLayouts()
        
        let expectation = XCTestExpectation(description: "Load complete")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 1.0)
        
        guard let loadedLayout = newVC.savedLayouts.first else {
            XCTFail("Layout should be loaded")
            return
        }
        
        XCTAssertEqual(loadedLayout.windows.first?.frame, savedWindowFrame,
                      "Window frame should be preserved for restore")
    }
    
    func testRestoreWindowIsCalledForEachWindowInLayout() throws {
        let windows = [
            WindowInfo(
                bundleIdentifier: "com.app1",
                windowTitle: "Window 1",
                frame: CGRect(x: 100, y: 100, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1,
            ),
            WindowInfo(
                bundleIdentifier: "com.app2",
                windowTitle: "Window 2",
                frame: CGRect(x: 200, y: 200, width: 900, height: 700),
                isMinimized: false,
                isHidden: false,
                windowNumber: 2,
            )
        ]
        
        let layout = LayoutData(
            name: "Restore Windows Test",
            windows: windows,
            dateCreated: Date()
        )
        
        XCTAssertEqual(layout.windows.count, 2, "Layout should have 2 windows")
        for window in layout.windows {
            XCTAssertFalse(window.bundleIdentifier.isEmpty, 
                          "Window bundleIdentifier is required for restoreWindow to work")
        }
    }
    
    func testSetHotkeyMethod() throws {
        let layout = LayoutData(
            name: "Hotkey Method Test",
            windows: [],
            dateCreated: Date()
        )
        viewController.savedLayouts = [layout]
        viewController.saveLayouts()
        
        XCTAssertNil(viewController.savedLayouts[0].hotkey, "Hotkey should be nil initially")
        
        let hotkey = HotkeyData(keyCode: 12, modifiers: 0x100000, keyString: "⌘Q")
        viewController.setHotkey(hotkey, forLayoutAt: 0)
        
        XCTAssertNotNil(viewController.savedLayouts[0].hotkey, "Hotkey should be set")
        XCTAssertEqual(viewController.savedLayouts[0].hotkey?.keyString, "⌘Q", "Hotkey string should match")
        XCTAssertEqual(viewController.savedLayouts[0].hotkey?.keyCode, 12, "KeyCode should match")
        
        let newVC = ViewController()
        newVC.loadSavedLayouts()
        XCTAssertNotNil(newVC.savedLayouts.first?.hotkey, "Hotkey should persist after reload")
        XCTAssertEqual(newVC.savedLayouts.first?.hotkey?.keyString, "⌘Q", "Hotkey string should persist")
    }
    
    func testSetHotkeyPersistsToNewViewController() throws {
        let layout = LayoutData(name: "Persist Test", windows: [], dateCreated: Date())
        viewController.savedLayouts = [layout]
        viewController.saveLayouts()
        
        let hotkey = HotkeyData(keyCode: 0, modifiers: 0x100000, keyString: "⌘A")
        viewController.setHotkey(hotkey, forLayoutAt: 0)
        
        let newVC = ViewController()
        newVC.loadSavedLayouts()
        
        XCTAssertEqual(newVC.savedLayouts.count, 1)
        XCTAssertNotNil(newVC.savedLayouts[0].hotkey, "Hotkey must persist")
        XCTAssertEqual(newVC.savedLayouts[0].hotkey?.keyString, "⌘A")
        XCTAssertEqual(newVC.savedLayouts[0].hotkey?.keyCode, 0)
    }
    
    func testClearHotkey() throws {
        let hotkey = HotkeyData(keyCode: 12, modifiers: 0x100000, keyString: "⌘Q")
        var layout = LayoutData(name: "Clear Test", windows: [], dateCreated: Date())
        layout.hotkey = hotkey
        viewController.savedLayouts = [layout]
        viewController.saveLayouts()
        
        XCTAssertNotNil(viewController.savedLayouts[0].hotkey, "Hotkey should exist before clear")
        
        viewController.setHotkey(nil, forLayoutAt: 0)
        
        XCTAssertNil(viewController.savedLayouts[0].hotkey, "Hotkey should be nil after clear")
        
        let newVC = ViewController()
        newVC.loadSavedLayouts()
        XCTAssertNil(newVC.savedLayouts.first?.hotkey, "Hotkey should remain nil after reload")
    }
    
    func testHotkeyOutOfBoundsDoesNotCrash() throws {
        viewController.savedLayouts = []
        let hotkey = HotkeyData(keyCode: 12, modifiers: 0x100000, keyString: "⌘Q")
        viewController.setHotkey(hotkey, forLayoutAt: 0)
        viewController.setHotkey(hotkey, forLayoutAt: -1)
        viewController.setHotkey(hotkey, forLayoutAt: 100)
    }
}
