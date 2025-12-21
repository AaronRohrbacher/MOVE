import CoreGraphics
import Foundation

nonisolated(unsafe) struct WindowInfo: Codable, Sendable {
    let bundleIdentifier: String
    let windowTitle: String
    let frame: CGRect
    let isMinimized: Bool
    let isHidden: Bool
    let windowNumber: CGWindowID
    var windowIndex: Int = 0
    
    init(bundleIdentifier: String, windowTitle: String, frame: CGRect, isMinimized: Bool, isHidden: Bool, windowNumber: CGWindowID, windowIndex: Int = 0) {
        self.bundleIdentifier = bundleIdentifier
        self.windowTitle = windowTitle
        self.frame = frame
        self.isMinimized = isMinimized
        self.isHidden = isHidden
        self.windowNumber = windowNumber
        self.windowIndex = windowIndex
    }
    
    var groupKey: String {
        return "\(bundleIdentifier)|\(windowTitle)"
    }
}




