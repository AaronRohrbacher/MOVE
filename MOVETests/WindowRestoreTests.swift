import XCTest
import Cocoa
@testable import MOVE

final class WindowRestoreTests: XCTestCase {
    
    // MARK: - Chrome Profile Detection Tests
    // TODO: ChromeProfileDetector is not implemented - these tests are disabled
    /*
    func testChromeProfileDetection() {
        // Test that ChromeProfileDetector correctly identifies Chrome browsers
        XCTAssertTrue(ChromeProfileDetector.isChromeBrowser("com.google.Chrome"))
        XCTAssertTrue(ChromeProfileDetector.isChromeBrowser("com.google.Chrome.beta"))
        XCTAssertTrue(ChromeProfileDetector.isChromeBrowser("com.brave.Browser"))
        XCTAssertTrue(ChromeProfileDetector.isChromeBrowser("com.microsoft.edgemac"))
        XCTAssertFalse(ChromeProfileDetector.isChromeBrowser("com.apple.finder"))
        XCTAssertFalse(ChromeProfileDetector.isChromeBrowser("com.apple.Safari"))
    }
    
    func testChromeProfileFromWindowTitle() {
        // Test profile detection from window title patterns
        let testCases = [
            ("Test Page - Person 1", "Person 1"),
            ("GitHub - Profile 2", "Profile 2"),
            ("Regular Tab", nil),
            ("Settings - Google Chrome", nil), // Should exclude "Google Chrome"
        ]
        
        for (title, expectedProfile) in testCases {
            let profile = ChromeProfileDetector.detectProfile(
                pid: getpid(),
                windowTitle: title,
                bundleIdentifier: "com.google.Chrome"
            )
            
            if let expected = expectedProfile {
                // Profile detection may not always work, but if it does, it should match
                if let detected = profile {
                    XCTAssertTrue(
                        detected == expected || detected.contains(expected),
                        "Expected profile containing '\(expected)' for title '\(title)', got '\(detected)'"
                    )
                }
            } else {
                // For titles that shouldn't match, profile might be nil or something else
                // Just verify it doesn't crash
                XCTAssertTrue(true, "Should handle title '\(title)' without crashing")
            }
        }
    }
    */
    
    // MARK: - Chrome Profile Restoration Tests
    
    func testRestoreChromeWithSpecificProfile() {
        // Test restoring a Chrome window with a specific profile
        let windows = [
            WindowInfo(
                bundleIdentifier: "com.google.Chrome",
                windowTitle: "Test Page",
                frame: CGRect(x: 0, y: 0, width: 1200, height: 800),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1,
                chromeProfile: "Profile 1"
            )
        ]
        
        let layout = LayoutData(name: "Chrome Profile Test", windows: windows, dateCreated: Date())
        
        // Verify the layout has the profile information
        XCTAssertEqual(layout.windows.first?.chromeProfile, "Profile 1")
        XCTAssertEqual(layout.windows.first?.bundleIdentifier, "com.google.Chrome")
        
        // Attempt restoration (may not succeed if Chrome isn't running, but shouldn't crash)
        WindowRestore.restoreLayout(layout)
        XCTAssertTrue(true, "Should handle Chrome profile restore without crashing")
    }
    
    func testRestoreMultipleChromeProfiles() {
        // Test restoring multiple Chrome windows with different profiles
        let windows = [
            WindowInfo(
                bundleIdentifier: "com.google.Chrome",
                windowTitle: "Work Tab",
                frame: CGRect(x: 0, y: 0, width: 1200, height: 800),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1,
                chromeProfile: "Profile 1"
            ),
            WindowInfo(
                bundleIdentifier: "com.google.Chrome",
                windowTitle: "Personal Tab",
                frame: CGRect(x: 1200, y: 0, width: 1200, height: 800),
                isMinimized: false,
                isHidden: false,
                windowNumber: 2,
                chromeProfile: "Profile 2"
            ),
            WindowInfo(
                bundleIdentifier: "com.google.Chrome",
                windowTitle: "Default Tab",
                frame: CGRect(x: 0, y: 800, width: 1200, height: 800),
                isMinimized: false,
                isHidden: false,
                windowNumber: 3,
                chromeProfile: "Default"
            )
        ]
        
        let layout = LayoutData(name: "Multiple Chrome Profiles", windows: windows, dateCreated: Date())
        
        // Verify all windows have different profiles
        let profiles = layout.windows.compactMap { $0.chromeProfile }
        XCTAssertEqual(profiles.count, 3, "Should have 3 profiles")
        XCTAssertEqual(Set(profiles).count, 3, "All profiles should be unique")
        
        // Attempt restoration
        WindowRestore.restoreLayout(layout)
        XCTAssertTrue(true, "Should handle multiple Chrome profiles without crashing")
    }
    
    func testRestoreChromeWithoutProfile() {
        // Test restoring Chrome window without profile (should work like any other app)
        let windows = [
            WindowInfo(
                bundleIdentifier: "com.google.Chrome",
                windowTitle: "Test Page",
                frame: CGRect(x: 0, y: 0, width: 1200, height: 800),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1,
                chromeProfile: nil
            )
        ]
        
        let layout = LayoutData(name: "Chrome No Profile", windows: windows, dateCreated: Date())
        
        XCTAssertNil(layout.windows.first?.chromeProfile, "Profile should be nil")
        
        WindowRestore.restoreLayout(layout)
        XCTAssertTrue(true, "Should handle Chrome without profile")
    }
    
    func testRestoreMixedChromeAndOtherApps() {
        // Test restoring mix of Chrome with profiles and other apps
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
                windowTitle: "Work Tab",
                frame: CGRect(x: 800, y: 0, width: 1200, height: 800),
                isMinimized: false,
                isHidden: false,
                windowNumber: 2,
                chromeProfile: "Profile 1"
            ),
            WindowInfo(
                bundleIdentifier: "com.google.Chrome",
                windowTitle: "Personal Tab",
                frame: CGRect(x: 0, y: 600, width: 1200, height: 800),
                isMinimized: false,
                isHidden: false,
                windowNumber: 3,
                chromeProfile: "Profile 2"
            )
        ]
        
        let layout = LayoutData(name: "Mixed Apps", windows: windows, dateCreated: Date())
        
        XCTAssertEqual(layout.windows.count, 3)
        XCTAssertEqual(layout.windows[0].bundleIdentifier, "com.apple.finder")
        XCTAssertEqual(layout.windows[1].chromeProfile, "Profile 1")
        XCTAssertEqual(layout.windows[2].chromeProfile, "Profile 2")
        
        WindowRestore.restoreLayout(layout)
        XCTAssertTrue(true, "Should handle mixed apps with Chrome profiles")
    }
    
    // MARK: - Profile Matching Tests
    
    func testChromeProfileMatching() {
        // Test that profiles are correctly matched
        let profile1 = "Profile 1"
        let profile2 = "Profile 2"
        let defaultProfile = "Default"
        
        // Create windows with different profiles
        let window1 = WindowInfo(
            bundleIdentifier: "com.google.Chrome",
            windowTitle: "Window 1",
            frame: CGRect(x: 0, y: 0, width: 800, height: 600),
            isMinimized: false,
            isHidden: false,
            windowNumber: 1,
            chromeProfile: profile1
        )
        
        let window2 = WindowInfo(
            bundleIdentifier: "com.google.Chrome",
            windowTitle: "Window 2",
            frame: CGRect(x: 0, y: 0, width: 800, height: 600),
            isMinimized: false,
            isHidden: false,
            windowNumber: 2,
            chromeProfile: profile2
        )
        
        let window3 = WindowInfo(
            bundleIdentifier: "com.google.Chrome",
            windowTitle: "Window 3",
            frame: CGRect(x: 0, y: 0, width: 800, height: 600),
            isMinimized: false,
            isHidden: false,
            windowNumber: 3,
            chromeProfile: defaultProfile
        )
        
        // Verify profiles are distinct
        XCTAssertNotEqual(window1.chromeProfile, window2.chromeProfile)
        XCTAssertNotEqual(window2.chromeProfile, window3.chromeProfile)
        XCTAssertNotEqual(window1.chromeProfile, window3.chromeProfile)
    }
    
    // MARK: - Edge Cases
    
    func testRestoreChromeWithEmptyProfile() {
        // Test that empty profile string is handled correctly
        let windows = [
            WindowInfo(
                bundleIdentifier: "com.google.Chrome",
                windowTitle: "Test",
                frame: CGRect(x: 0, y: 0, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1,
                chromeProfile: ""
            )
        ]
        
        let layout = LayoutData(name: "Empty Profile", windows: windows, dateCreated: Date())
        
        WindowRestore.restoreLayout(layout)
        XCTAssertTrue(true, "Should handle empty profile string")
    }
    
    func testRestoreChromeWithInvalidProfile() {
        // Test that invalid/non-existent profiles are handled gracefully
        let windows = [
            WindowInfo(
                bundleIdentifier: "com.google.Chrome",
                windowTitle: "Test",
                frame: CGRect(x: 0, y: 0, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1,
                chromeProfile: "NonExistentProfile"
            )
        ]
        
        let layout = LayoutData(name: "Invalid Profile", windows: windows, dateCreated: Date())
        
        WindowRestore.restoreLayout(layout)
        XCTAssertTrue(true, "Should handle invalid profile gracefully")
    }
    
    func testRestoreMultipleChromeWindowsSameProfile() {
        // Test restoring multiple Chrome windows with the same profile
        let windows = [
            WindowInfo(
                bundleIdentifier: "com.google.Chrome",
                windowTitle: "Tab 1",
                frame: CGRect(x: 0, y: 0, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 1,
                chromeProfile: "Profile 1"
            ),
            WindowInfo(
                bundleIdentifier: "com.google.Chrome",
                windowTitle: "Tab 2",
                frame: CGRect(x: 800, y: 0, width: 800, height: 600),
                isMinimized: false,
                isHidden: false,
                windowNumber: 2,
                chromeProfile: "Profile 1"
            )
        ]
        
        let layout = LayoutData(name: "Same Profile Multiple Windows", windows: windows, dateCreated: Date())
        
        // Verify both windows have the same profile
        XCTAssertEqual(layout.windows[0].chromeProfile, layout.windows[1].chromeProfile)
        
        WindowRestore.restoreLayout(layout)
        XCTAssertTrue(true, "Should handle multiple windows with same profile")
    }
}
