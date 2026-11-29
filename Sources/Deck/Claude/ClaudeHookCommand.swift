import Foundation

enum ClaudeHookCommand {
    static let argument = "claude-hook"

    static func run() -> Int32 {
        let input = FileHandle.standardInput.readDataToEndOfFile()
        guard let event = ClaudeEvent(hookPayload: input, environment: ProcessInfo.processInfo.environment) else { return 0 }
        DistributedNotificationCenter.default().postNotificationName(
            ClaudeEvent.notificationName,
            object: nil,
            userInfo: event.userInfo,
            deliverImmediately: true
        )
        return 0
    }
}
