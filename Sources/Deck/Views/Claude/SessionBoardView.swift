import SwiftUI

struct SessionBoardView: View {
    @Environment(ClaudeAlertCenter.self) private var alerts

    private var board: ClaudeSessionBoard { alerts.board }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Sessions", trailing: board.waitingCount > 0 ? "\(board.waitingCount) waiting on you" : nil)
            if board.sessions.isEmpty {
                EmptyRowText(text: "No sessions yet. Start Claude in a terminal and it shows up here, live.")
                    .card()
            } else {
                VStack(spacing: 0) {
                    ForEach(board.sessions) { session in
                        SessionRow(session: session, onJump: { alerts.jump(to: session.id) }, onDismiss: { board.dismiss(session.id) })
                        if session.id != board.sessions.last?.id {
                            CardDivider()
                        }
                    }
                }
                .card()
                if board.waitingCount > 0 {
                    HStack {
                        Spacer()
                        Button("Clear finished", action: board.clearFinished)
                            .buttonStyle(DeckButtonStyle())
                    }
                }
            }
        }
    }
}

private struct SessionRow: View {
    let session: ClaudeSession
    let onJump: () -> Void
    let onDismiss: () -> Void

    private var canJump: Bool { session.terminal != .none }

    var body: some View {
        HStack(spacing: 10) {
            StateTag(state: session.state)
            VStack(alignment: .leading, spacing: 2) {
                Text(session.project)
                    .font(Theme.text(13, .medium))
                    .lineLimit(1)
                    .truncationMode(.middle)
                StateDetail(state: session.state)
            }
            Spacer(minLength: 6)
            if canJump {
                Button("Jump", action: onJump)
                    .buttonStyle(DeckButtonStyle(kind: session.isWaitingOnYou ? .primary : .plain))
                    .help("Bring this session's terminal to the front")
            }
            if session.isWaitingOnYou {
                RemoveButton(isVisible: true, action: onDismiss)
                    .help("Dismiss")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
    }
}

private struct StateTag: View {
    let state: ClaudeSession.State

    var body: some View {
        HStack(spacing: 6) {
            Group {
                if case .working = state {
                    ProgressView()
                        .controlSize(.mini)
                } else {
                    Image(systemName: symbol)
                        .font(.system(size: 12, weight: .medium))
                }
            }
            .frame(width: 16, height: 16)
            Text(title)
                .font(Theme.text(11, .medium))
        }
        .foregroundStyle(color)
        .frame(width: 92, alignment: .leading)
    }

    private var title: String {
        switch state {
        case .working: "Working"
        case .done: "Done"
        case .needsYou(.question, _): "Question"
        case .needsYou: "Permission"
        case .failed: "Error"
        }
    }

    private var symbol: String {
        switch state {
        case .working: ""
        case .done: "checkmark"
        case .needsYou(.question, _): "questionmark.bubble"
        case .needsYou: "hand.raised"
        case .failed: "exclamationmark.triangle"
        }
    }

    private var color: Color {
        switch state {
        case .working, .done: Theme.secondary
        case .needsYou: Theme.warning
        case .failed: Theme.danger
        }
    }
}

private struct StateDetail: View {
    let state: ClaudeSession.State

    var body: some View {
        Group {
            switch state {
            case .working(let since):
                Text(timerInterval: since...Date.distantFuture, countsDown: false)
            case .done(let at, let took):
                if let took {
                    Text("took \(Self.duration(took)) · ") + Text(at, style: .relative) + Text(" ago")
                } else {
                    Text(at, style: .relative) + Text(" ago")
                }
            case .needsYou(_, let at), .failed(let at):
                Text("waiting ") + Text(at, style: .relative)
            }
        }
        .font(Theme.text(11))
        .foregroundStyle(Theme.secondary)
        .lineLimit(1)
    }

    private static func duration(_ seconds: TimeInterval) -> String {
        let total = Int(seconds.rounded())
        return total < 60 ? "\(total)s" : "\(total / 60)m \(total % 60)s"
    }
}
