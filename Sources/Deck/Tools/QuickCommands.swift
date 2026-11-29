import Foundation

enum QuickCommands {
    static func lockScreen() async {
        _ = await Shell.run("/usr/bin/pmset", ["displaysleepnow"])
    }

    static func restart(_ process: String) async {
        _ = await Shell.run("/usr/bin/killall", [process])
    }

    static func inputVolume() async -> Int? {
        let result = await Shell.run("/usr/bin/osascript", ["-e", "input volume of (get volume settings)"])
        return Int(result.output.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    static func setInputVolume(_ level: Int) async {
        _ = await Shell.run("/usr/bin/osascript", ["-e", "set volume input volume \(level)"])
    }
}
