import Darwin
import Foundation
import Observation

struct ListeningPort: Identifiable, Equatable, Sendable {
    let port: Int
    let pid: Int32
    let command: String

    var id: String { "\(pid):\(port)" }
}

@MainActor
@Observable
final class PortScanner {
    private(set) var ports: [ListeningPort] = []
    private(set) var isScanning = false

    func scan() async {
        isScanning = true
        defer { isScanning = false }
        let result = await Shell.run("/usr/sbin/lsof", ["-nP", "-iTCP", "-sTCP:LISTEN", "-Fpcn"])
        ports = Self.parse(result.output).filter { !Self.isSystemProcess($0.pid) }
    }

    func kill(_ port: ListeningPort) async {
        Darwin.kill(port.pid, SIGTERM)
        try? await Task.sleep(for: .milliseconds(600))
        await scan()
    }

    nonisolated private static func isSystemProcess(_ pid: Int32) -> Bool {
        var buffer = [CChar](repeating: 0, count: Int(MAXPATHLEN))
        guard proc_pidpath(pid, &buffer, UInt32(buffer.count)) > 0 else { return true }
        let path = String(cString: buffer)
        return path.hasPrefix("/System/") || path.hasPrefix("/usr/libexec/") || path.hasPrefix("/usr/sbin/")
    }

    nonisolated static func parse(_ output: String) -> [ListeningPort] {
        var found: Set<String> = []
        var ports: [ListeningPort] = []
        var pid: Int32 = 0
        var command = ""
        for line in output.split(separator: "\n") {
            guard let tag = line.first else { continue }
            let value = String(line.dropFirst())
            switch tag {
            case "p": pid = Int32(value) ?? 0
            case "c": command = value
            case "n":
                guard let portText = value.split(separator: ":").last, let port = Int(portText) else { continue }
                let entry = ListeningPort(port: port, pid: pid, command: command)
                if found.insert(entry.id).inserted { ports.append(entry) }
            default: continue
            }
        }
        return ports.sorted { $0.port < $1.port }
    }
}
