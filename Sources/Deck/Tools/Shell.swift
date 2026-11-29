import Foundation

enum Shell {
    struct Result: Sendable {
        let status: Int32
        let output: String
        var errorOutput = ""
    }

    static func run(_ executable: String, _ arguments: [String], environment: [String: String]? = nil) async -> Result {
        await withCheckedContinuation { continuation in
            let process = Process()
            let pipe = Pipe()
            let errorPipe = Pipe()
            process.executableURL = URL(fileURLWithPath: executable)
            process.arguments = arguments
            process.standardOutput = pipe
            process.standardError = errorPipe
            if let environment {
                process.environment = environment
            }
            process.terminationHandler = { process in
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()
                continuation.resume(returning: Result(
                    status: process.terminationStatus,
                    output: String(decoding: data, as: UTF8.self),
                    errorOutput: String(decoding: errorData, as: UTF8.self)
                ))
            }
            do {
                try process.run()
            } catch {
                continuation.resume(returning: Result(status: -1, output: "", errorOutput: error.localizedDescription))
            }
        }
    }
}
