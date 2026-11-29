import Foundation

enum LegacyDefaults {
    private static let legacyDomain = "com.vishaalvenkatesan.hum"
    private static let migratedKey = "migratedFromHum"

    static func migrateIfNeeded(into defaults: UserDefaults = .standard) {
        guard !defaults.bool(forKey: migratedKey) else { return }
        if let legacy = defaults.persistentDomain(forName: legacyDomain) {
            for (key, value) in legacy where defaults.object(forKey: key) == nil {
                defaults.set(value, forKey: key)
            }
        }
        defaults.set(true, forKey: migratedKey)
    }
}
