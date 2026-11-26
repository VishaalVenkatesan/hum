import AppKit

enum ClaudeSoundPack: String, CaseIterable, Identifiable {
    case glass
    case pop
    case hero
    case submarine
    case ping
    case purr

    var id: String { rawValue }

    var title: String { rawValue.capitalized }

    var soundName: NSSound.Name { NSSound.Name(rawValue.capitalized) }
}
