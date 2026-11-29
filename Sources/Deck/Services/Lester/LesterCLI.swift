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

    private static let missing = Failure(message: "Lester CLI not found at ~/.local/bin/lester.")

    static func agenda(_ action: Action, _ argument: String) async -> Failure? {
        guard FileManager.default.isExecutableFile(atPath: executable) else { return missing }
        let result = await Shell.run(executable, ["agenda", action.rawValue, argument], environment: environment)
        guard result.status != 0 else { return nil }
        return failure(from: result)
    }

    static func usage() async -> Result<[ClaudeAccountUsage], Failure> {
        guard FileManager.default.isExecutableFile(atPath: executable) else { return .failure(missing) }
        let result = await Shell.run(executable, ["usage", "--json"], environment: environment)
        guard result.status == 0 else { return .failure(failure(from: result)) }
        do {
            return .success(try JSONDecoder().decode([ClaudeAccountUsage].self, from: Data(result.output.utf8)))
        } catch {
            return .failure(Failure(message: "Lester's usage reply didn't make sense. Update Lester."))
        }
    }

    private static func failure(from result: Shell.Result) -> Failure {
        let detail = [result.errorOutput, result.output]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .first { !$0.isEmpty }
        return Failure(message: detail ?? "Exited with code \(result.status).")
    }
}
