import CoreGraphics
import Foundation

struct WindowInfo: Codable, Sendable {
    let bundleIdentifier: String
    let windowTitle: String
    let frame: CGRect
    let isMinimized: Bool
    let isHidden: Bool
    let windowNumber: CGWindowID
    var windowIndex: Int
    var chromeProfile: String?
    
    init(bundleIdentifier: String, windowTitle: String, frame: CGRect, isMinimized: Bool, isHidden: Bool, windowNumber: CGWindowID, windowIndex: Int = 0, chromeProfile: String? = nil) {
        self.bundleIdentifier = bundleIdentifier
        self.windowTitle = windowTitle
        self.frame = frame
        self.isMinimized = isMinimized
        self.isHidden = isHidden
        self.windowNumber = windowNumber
        self.windowIndex = windowIndex
        self.chromeProfile = chromeProfile
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        bundleIdentifier = try container.decode(String.self, forKey: .bundleIdentifier)
        windowTitle = try container.decode(String.self, forKey: .windowTitle)
        frame = try container.decode(CGRect.self, forKey: .frame)
        isMinimized = try container.decode(Bool.self, forKey: .isMinimized)
        isHidden = try container.decode(Bool.self, forKey: .isHidden)
        windowNumber = try container.decode(CGWindowID.self, forKey: .windowNumber)
        windowIndex = try container.decodeIfPresent(Int.self, forKey: .windowIndex) ?? 0
        chromeProfile = try container.decodeIfPresent(String.self, forKey: .chromeProfile)
    }
    
    var groupKey: String {
        return "\(bundleIdentifier)|\(windowTitle)"
    }
}




