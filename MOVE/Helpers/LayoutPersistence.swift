import Foundation

enum LayoutPersistence {
    private static let layoutsKey = "SavedLayouts"
    
    // Use standard UserDefaults which persists across app updates
    // UserDefaults.standard automatically persists to ~/Library/Preferences/com.aaronrohrbacher.MOVE.plist
    // This persists when the app is replaced in Applications folder as long as bundle ID and signing match
    private static var userDefaults: UserDefaults {
        return _userDefaults ?? UserDefaults.standard
    }
    
    // Allow dependency injection for testing
    private static var _userDefaults: UserDefaults?
    
    static func setUserDefaults(_ defaults: UserDefaults?) {
        _userDefaults = defaults
    }

    static func loadSavedLayouts() -> [LayoutData] {
        if let data = userDefaults.data(forKey: layoutsKey) {
            do {
                return try JSONDecoder().decode([LayoutData].self, from: data)
            } catch {
                print("Failed to load layouts: \(error)")
                return []
            }
        }
        return []
    }

    static func saveLayouts(_ layouts: [LayoutData]) {
        do {
            let data = try JSONEncoder().encode(layouts)
            userDefaults.set(data, forKey: layoutsKey)
            userDefaults.synchronize()
        } catch {
            print("Failed to save layouts: \(error)")
        }
    }
}




