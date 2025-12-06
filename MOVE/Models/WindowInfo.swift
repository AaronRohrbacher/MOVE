import CoreGraphics
import Foundation

nonisolated(unsafe) struct WindowInfo: Codable, Sendable {
    let bundleIdentifier: String
    let windowTitle: String
    let frame: CGRect
    let isMinimized: Bool
    let isHidden: Bool
    let windowNumber: CGWindowID
}








