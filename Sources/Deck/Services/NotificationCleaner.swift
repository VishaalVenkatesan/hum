import ApplicationServices
import Foundation

enum NotificationCleaner {
    enum Outcome {
        case cleared(Int)
        case needsPermission
        case failed
    }

    static func clearAll() async -> Outcome {
        guard isTrusted() else { return .needsPermission }
        return await withCheckedContinuation { continuation in
            let process = Process()
            let output = Pipe()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
            process.arguments = ["-e", script]
            process.standardOutput = output
            process.standardError = FileHandle.nullDevice
            process.terminationHandler = { process in
                let data = output.fileHandleForReading.readDataToEndOfFile()
                let count = Int(String(decoding: data, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0
                continuation.resume(returning: process.terminationStatus == 0 ? .cleared(count) : .failed)
            }
            do {
                try process.run()
            } catch {
                continuation.resume(returning: .failed)
            }
        }
    }

    private static func isTrusted() -> Bool {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    private static let script = """
    tell application "System Events" to tell process "NotificationCenter"
        set cleared to 0
        repeat 200 times
            try
                set firstNotification to button 1 of UI element 1 of scroll area 1 of group 1 of group 1 of window 1
            on error
                exit repeat
            end try
            try
                perform (first action of firstNotification whose name contains "Name:Clear All")
            on error
                try
                    perform (first action of firstNotification whose name contains "Name:Close")
                on error
                    exit repeat
                end try
            end try
            set cleared to cleared + 1
            delay 0.15
        end repeat
        return cleared
    end tell
    """
}
