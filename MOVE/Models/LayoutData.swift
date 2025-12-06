import CoreGraphics
import Foundation

nonisolated(unsafe) struct LayoutData: Codable, Sendable {
    let name: String
    let windows: [WindowInfo]
    let dateCreated: Date
    var hotkey: HotkeyData?
}

nonisolated(unsafe) struct HotkeyData: Codable, Sendable {
    let keyCode: UInt16
    let modifiers: UInt
    let keyString: String
}








