import CoreGraphics
import Foundation

struct LayoutData: Codable, Sendable {
    let name: String
    let windows: [WindowInfo]
    let dateCreated: Date
    var hotkey: HotkeyData?
}

struct HotkeyData: Codable, Sendable {
    let keyCode: UInt16
    let modifiers: UInt
    let keyString: String
}




