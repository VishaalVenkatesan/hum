import Foundation
import Observation

struct ClaudeSession: Identifiable, Equatable {
    enum State: Equatable {
        case working(since: Date)
        case done(at: Date, took: TimeInterval?)
        case needsYou(ClaudeEventKind, at: Date)
        case failed(at: Date)
    }

    let id: String
    var project: String
    var terminal: ClaudeTerminal
    var state: State

    var isWaitingOnYou: Bool {
        if case .working = state { return false }
        return true
    }

    var sortRank: Int {
        switch state {
        case .needsYou: 0
        case .failed: 1
        case .done: 2
        case .working: 3
        }
    }

    var since: Date {
        switch state {
        case .working(let date), .done(let date, _), .needsYou(_, let date), .failed(let date): date
        }
    }
}

@MainActor
@Observable
final class ClaudeSessionBoard {
    private(set) var sessions: [ClaudeSession] = []

    var waitingCount: Int { sessions.filter(\.isWaitingOnYou).count }

    private static let maxSessions = 10

    @discardableResult
    func apply(_ event: ClaudeEvent, at now: Date = .now) -> ClaudeSession? {
        let id = event.sessionID.isEmpty ? event.project : event.sessionID
        if event.kind == .ended {
            sessions.removeAll { $0.id == id }
            return nil
        }
        let previous = sessions.first { $0.id == id }
        let state: ClaudeSession.State
        switch event.kind {
        case .started, .ended:
            state = .working(since: now)
        case .done:
            if case .working(let since) = previous?.state {
                state = .done(at: now, took: now.timeIntervalSince(since))
            } else {
                state = .done(at: now, took: nil)
            }
        case .permission, .question:
            state = .needsYou(event.kind, at: now)
        case .failed:
            state = .failed(at: now)
        }
        let terminal = event.terminal == .none ? previous?.terminal ?? .none : event.terminal
        let session = ClaudeSession(id: id, project: event.project, terminal: terminal, state: state)
        sessions.removeAll { $0.id == id }
        sessions.append(session)
        sessions.sort { ($0.sortRank, $1.since) < ($1.sortRank, $0.since) }
        if sessions.count > Self.maxSessions {
            sessions.removeLast(sessions.count - Self.maxSessions)
        }
        return session
    }

    func session(id: String) -> ClaudeSession? {
        sessions.first { $0.id == id }
    }

    func dismiss(_ id: String) {
        sessions.removeAll { $0.id == id }
    }

    func clearFinished() {
        sessions.removeAll { $0.isWaitingOnYou }
    }
}
