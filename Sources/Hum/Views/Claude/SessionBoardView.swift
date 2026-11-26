import SwiftUI

struct SessionBoardView: View {
    @Environment(ClaudeAlertCenter.self) private var alerts

    private var board: ClaudeSessionBoard { alerts.board }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            BrutalHeader(title: "Sessions", trailing: board.waitingCount > 0 ? "\(board.waitingCount) WAITING ON YOU" : nil)
            if board.sessions.isEmpty {
                Text("No sessions yet. Start Claude in a terminal and it shows up here, live.")
                    .font(Brutal.mono(11))
                    .foregroundStyle(Brutal.dim)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .brutalBox()
            } else {
                VStack(spacing: 0) {
                    ForEach(board.sessions) { session in
                        SessionRow(session: session, onJump: { alerts.jump(to: session.id) }, onDismiss: { board.dismiss(session.id) })
                        if session.id != board.sessions.last?.id {
                            Rectangle().fill(Brutal.line).frame(height: Brutal.hairline)
                        }
                    }
                }
                .brutalBox()
                if board.waitingCount > 0 {
                    HStack {
                        Spacer()
                        Button("Clear finished", action: board.clearFinished)
                            .buttonStyle(BrutalButtonStyle())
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
                    .font(Brutal.mono(12, .semibold))
                    .lineLimit(1)
                    .truncationMode(.middle)
                StateDetail(state: session.state)
            }
            Spacer(minLength: 6)
            if canJump {
                Button("Jump", action: onJump)
                    .buttonStyle(BrutalButtonStyle(kind: session.isWaitingOnYou ? .primary : .plain))
                    .help("Bring this session's terminal to the front")
            }
            if session.isWaitingOnYou {
                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .bold))
                        .frame(width: 22, height: 28)
                }
                .buttonStyle(PressableStyle())
                .help("Dismiss")
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
    }
}

private struct StateTag: View {
    let state: ClaudeSession.State

    var body: some View {
        Text(title)
            .font(Brutal.label(9))
            .frame(width: 60, height: 20)
            .foregroundStyle(isWorking ? Brutal.ink : Brutal.background)
            .background(fill)
            .overlay(Rectangle().strokeBorder(isWorking ? Brutal.dim : fill, lineWidth: Brutal.hairline))
    }

    private var isWorking: Bool {
        if case .working = state { return true }
        return false
    }

    private var title: String {
        switch state {
        case .working: "WORKING"
        case .done: "DONE"
        case .needsYou(.question, _): "ASK"
        case .needsYou: "PERMIT"
        case .failed: "ERROR"
        }
    }

    private var fill: Color {
        switch state {
        case .working: .clear
        case .done: Brutal.accent
        case .needsYou, .failed: Brutal.alert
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
        .font(Brutal.mono(10))
        .foregroundStyle(Brutal.dim)
        .lineLimit(1)
    }

    private static func duration(_ seconds: TimeInterval) -> String {
        let total = Int(seconds.rounded())
        return total < 60 ? "\(total)s" : "\(total / 60)m \(total % 60)s"
    }
}
