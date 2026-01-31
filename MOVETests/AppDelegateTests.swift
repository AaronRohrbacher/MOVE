import XCTest
import Cocoa
@testable import MOVE

final class AppDelegateTests: XCTestCase {
    var appDelegate: AppDelegate!
    
    override func setUp() {
        super.setUp()
        appDelegate = AppDelegate()
    }
    
    override func tearDown() {
        appDelegate = nil
        super.tearDown()
    }
    
    func testAppDelegateInitialization() {
        XCTAssertNotNil(appDelegate, "AppDelegate should initialize")
    }
    
    func testApplicationDidFinishLaunching() {
        let notification = Notification(name: NSApplication.didFinishLaunchingNotification)
        appDelegate.applicationDidFinishLaunching(notification)
        
        // Just verify no crash
        XCTAssertTrue(true, "applicationDidFinishLaunching should not crash")
    }
    
    func testApplicationWillTerminate() {
        let notification = Notification(name: NSApplication.willTerminateNotification)
        appDelegate.applicationWillTerminate(notification)
        
        // Just verify no crash
        XCTAssertTrue(true, "applicationWillTerminate should not crash")
    }
    
    func testApplicationSupportsSecureRestorableState() {
        let result = appDelegate.applicationSupportsSecureRestorableState(NSApplication.shared)
        XCTAssertFalse(result, "Should return false for secure restorable state")
    }
}

