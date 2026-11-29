import Foundation

enum ClaudeEventKind: String, Sendable {
    case started
    case done
    case permission
    case question
    case failed
    case ended

    var chimeCount: Int {
        switch self {
        case .started, .ended: 0
        case .done: 1
        case .permission, .question: 2
        case .failed: 3
        }
    }

    var bannerBody: String? {
        switch self {
        case .started, .ended: nil
        case .done: "Finished and waiting for you"
        case .permission: "Needs your permission"
        case .question: "Has a question for you"
        case .failed: "Stopped with an error"
        }
    }
}

struct ClaudeTerminal: Sendable, Equatable {
    let program: String?
    let itermSessionID: String?

    static let none = ClaudeTerminal(program: nil, itermSessionID: nil)

    static func fromEnvironment(_ environment: [String: String]) -> ClaudeTerminal {
        let iterm = environment["ITERM_SESSION_ID"].flatMap { $0.split(separator: ":").last.map(String.init) }
        return ClaudeTerminal(program: environment["TERM_PROGRAM"], itermSessionID: iterm)
    }
}

struct ClaudeEvent: Sendable, Equatable {
    let kind: ClaudeEventKind
    let project: String
    let sessionID: String
    let terminal: ClaudeTerminal

    static let notificationName = Notification.Name("com.vishaalvenkatesan.deck.claude-event")

    var userInfo: [String: String] {
        var info = ["kind": kind.rawValue, "project": project, "session": sessionID]
        info["termProgram"] = terminal.program
        info["itermSession"] = terminal.itermSessionID
        return info
    }

    init(kind: ClaudeEventKind, project: String, sessionID: String, terminal: ClaudeTerminal = .none) {
        self.kind = kind
        self.project = project
        self.sessionID = sessionID
        self.terminal = terminal
    }

    init?(userInfo: [AnyHashable: Any]?) {
        guard
            let info = userInfo as? [String: String],
            let rawKind = info["kind"],
            let kind = ClaudeEventKind(rawValue: rawKind),
            let project = info["project"]
        else { return nil }
        self.init(
            kind: kind,
            project: project,
            sessionID: info["session"] ?? "",
            terminal: ClaudeTerminal(program: info["termProgram"], itermSessionID: info["itermSession"])
        )
    }

    init?(hookPayload data: Data, environment: [String: String]) {
        guard let payload = try? JSONDecoder().decode(HookPayload.self, from: data), let kind = payload.kind else { return nil }
        let folder = payload.cwd.map { URL(fileURLWithPath: $0).lastPathComponent } ?? ""
        self.init(
            kind: kind,
            project: folder.isEmpty ? "Claude" : folder,
            sessionID: payload.sessionID ?? "",
            terminal: .fromEnvironment(environment)
        )
    }
}

private struct HookPayload: Decodable {
    let hookEventName: String
    let cwd: String?
    let sessionID: String?
    let notificationType: String?

    enum CodingKeys: String, CodingKey {
        case hookEventName = "hook_event_name"
        case cwd
        case sessionID = "session_id"
        case notificationType = "notification_type"
    }

    var kind: ClaudeEventKind? {
        switch hookEventName {
        case "UserPromptSubmit": .started
        case "Stop": .done
        case "StopFailure": .failed
        case "SessionEnd": .ended
        case "Notification":
            switch notificationType {
            case "permission_prompt": .permission
            case "elicitation_dialog": .question
            default: nil
            }
        default: nil
        }
    }
}
