enum Preferences {
    static let showTrackInMenuBar = "showTrackInMenuBar"
    static let hotKeysEnabled = "hotKeysEnabled"
    static let mediaKeysEnabled = "mediaKeysEnabled"
    static let showLyrics = "showLyrics"
    static let callBehavior = "callBehavior"
    static let lastTab = "lastTab"
    static let lastToolsTab = "lastToolsTab"
    static let clipboardHistory = "clipboardHistory"
    static let claudeSound = "claudeSound"
    static let claudeQuietThreshold = "claudeQuietThreshold"
    static let claudeBanners = "claudeBanners"
    static let claudeSoundPack = "claudeSoundPack"
    static let windowTarget = "windowTarget"
}

enum CallBehavior: String, CaseIterable, Identifiable {
    case off
    case lower
    case pause

    var id: String { rawValue }

    var title: String {
        switch self {
        case .off: "Do Nothing"
        case .lower: "Lower Music"
        case .pause: "Pause Music"
        }
    }

    var shortTitle: String {
        switch self {
        case .off: "Nothing"
        case .lower: "Lower"
        case .pause: "Pause"
        }
    }
}

enum WindowTarget: String, CaseIterable, Identifiable {
    case laptop
    case monitor
    case anywhere

    var id: String { rawValue }

    var title: String {
        switch self {
        case .laptop: "Laptop"
        case .monitor: "Monitor"
        case .anywhere: "Anywhere"
        }
    }
}
