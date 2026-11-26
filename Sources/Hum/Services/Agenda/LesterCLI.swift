import Foundation

enum LesterCLI {
    enum Action: String {
        case add
        case build
        case done
        case drop
    }

    struct Failure: Error {
        let message: String
    }

    private static let home = FileManager.default.homeDirectoryForCurrentUser.path
    private static let executable = "\(home)/.local/bin/lester"

    private static var environment: [String: String] {
        var environment = ProcessInfo.processInfo.environment
        let path = ["\(home)/.local/bin", "/opt/homebrew/bin", "/usr/local/bin", "/usr/bin", "/bin", "/usr/sbin", "/sbin"]
        environment["PATH"] = (path + [environment["PATH"] ?? ""]).filter { !$0.isEmpty }.joined(separator: ":")
        environment["HOME"] = home
        return environment
    }

    static func agenda(_ action: Action, _ argument: String) async -> Failure? {
        guard FileManager.default.isExecutableFile(atPath: executable) else {
            return Failure(message: "Lester CLI not found at ~/.local/bin/lester.")
        }
        let result = await Shell.run(executable, ["agenda", action.rawValue, argument], environment: environment)
        guard result.status != 0 else { return nil }
        let detail = [result.errorOutput, result.output]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .first { !$0.isEmpty }
        return Failure(message: detail ?? "Exited with code \(result.status).")
    }
}
