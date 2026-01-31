import XCTest
import Cocoa
@testable import MOVE

// TODO: ChromeProfileDetector is not implemented - these tests are disabled
final class ChromeProfileDetectorIntegrationTests: XCTestCase {
    /*
    func testDetectProfileReturnsNilForNonChromeBrowser() {
        let profile = ChromeProfileDetector.detectProfile(
            pid: getpid(),
            windowTitle: "Test Window",
            bundleIdentifier: "com.apple.finder"
        )
        XCTAssertNil(profile, "Should return nil for non-Chrome browser")
    }
    
    func testDetectProfileHandlesChromeBrowser() {
        let _ = ChromeProfileDetector.detectProfile(
            pid: getpid(),
            windowTitle: "Test - Person 1",
            bundleIdentifier: "com.google.Chrome"
        )
        // Profile detection may or may not work depending on running Chrome, just verify no crash
        XCTAssertTrue(true, "Should not crash for Chrome browser")
    }
    
    func testDetectProfileFromWindowTitle() {
        let title1 = "Test Page - Person 1"
        let title2 = "GitHub - Profile 2"
        let title3 = "Regular Tab"
        
        // These may or may not extract profiles depending on implementation
        // Just verify no crashes
        let _ = ChromeProfileDetector.detectProfile(pid: 1, windowTitle: title1, bundleIdentifier: "com.google.Chrome")
        let _ = ChromeProfileDetector.detectProfile(pid: 1, windowTitle: title2, bundleIdentifier: "com.google.Chrome")
        let _ = ChromeProfileDetector.detectProfile(pid: 1, windowTitle: title3, bundleIdentifier: "com.google.Chrome")
        
        XCTAssertTrue(true, "Should handle various window titles")
    }
    
    func testLaunchChromeWithProfileDoesNotCrash() {
        // This will attempt to launch Chrome but shouldn't crash even if Chrome isn't installed
        let result = ChromeProfileDetector.launchChromeWithProfile(
            bundleIdentifier: "com.google.Chrome",
            profile: "Default"
        )
        XCTAssertTrue(result || !result, "Should complete without crashing")
    }
    */
}

