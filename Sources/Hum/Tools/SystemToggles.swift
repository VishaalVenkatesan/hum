import AppKit
import Observation

@MainActor
@Observable
final class SystemToggles {
    private(set) var desktopIconsHidden = !SystemToggles.finderBool("CreateDesktop", default: true)
    private(set) var hiddenFilesShown = SystemToggles.finderBool("AppleShowAllFiles", default: false)
    private(set) var isDarkMode = NSApp?.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua

    func setDesktopIconsHidden(_ hidden: Bool) async {
        await writeFinder("CreateDesktop", !hidden)
        desktopIconsHidden = hidden
    }

    func setHiddenFilesShown(_ shown: Bool) async {
        await writeFinder("AppleShowAllFiles", shown)
        hiddenFilesShown = shown
    }

    func setDarkMode(_ dark: Bool) async {
        let script = "tell application \"System Events\" to tell appearance preferences to set dark mode to \(dark)"
        let result = await Shell.run("/usr/bin/osascript", ["-e", script])
        if result.status == 0 { isDarkMode = dark }
    }

    func ejectAll() -> Int {
        let keys: [URLResourceKey] = [.volumeIsEjectableKey, .volumeIsRemovableKey, .volumeIsInternalKey]
        let volumes = FileManager.default.mountedVolumeURLs(includingResourceValuesForKeys: keys, options: [.skipHiddenVolumes]) ?? []
        var ejected = 0
        for volume in volumes {
            guard let values = try? volume.resourceValues(forKeys: Set(keys)) else { continue }
            let external = values.volumeIsEjectable == true || values.volumeIsRemovable == true || values.volumeIsInternal == false
            guard external, volume.path != "/" else { continue }
            if (try? NSWorkspace.shared.unmountAndEjectDevice(at: volume)) != nil { ejected += 1 }
        }
        return ejected
    }

    private func writeFinder(_ key: String, _ value: Bool) async {
        _ = await Shell.run("/usr/bin/defaults", ["write", "com.apple.finder", key, "-bool", value ? "true" : "false"])
        _ = await Shell.run("/usr/bin/killall", ["Finder"])
    }

    private static func finderBool(_ key: String, default fallback: Bool) -> Bool {
        UserDefaults(suiteName: "com.apple.finder")?.object(forKey: key) as? Bool ?? fallback
    }
}
