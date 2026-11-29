import SwiftUI

struct ActionGrid: View {
    @Environment(AppController.self) private var app
    @Environment(\.dismiss) private var dismiss

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 2)

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Actions")
            LazyVGrid(columns: columns, spacing: 8) {
                ActionTile(title: "Copy text from screen", detail: "⌃⌥T") { closeThen(app.copyTextFromScreen) }
                ActionTile(title: "Pick color", detail: app.lastPickedColor.map { "Last \($0)" } ?? "⌃⌥C") { closeThen(app.pickColor) }
                ActionTile(title: "Clean keyboard", detail: "Locks keys") { closeThen(app.cleanKeyboard) }
                ActionTile(title: "Clear notifications", detail: "⌃⌥N", action: app.clearNotifications)
                ActionTile(title: app.micMutedFrom == nil ? "Mute microphone" : "Unmute microphone", detail: "⌃⌥K", isOn: app.micMutedFrom != nil, action: app.toggleMic)
                ActionTile(title: "Swap main display", detail: "⌃⌥D", action: app.toggleMainDisplay)
                ActionTile(title: "Eject all disks", detail: "Drives and images", action: app.ejectAll)
                ActionTile(title: "Lock screen", detail: "⌃⌥L") { closeThen { Task { await QuickCommands.lockScreen() } } }
            }
        }
    }

    private func closeThen(_ action: @escaping () -> Void) {
        dismiss()
        Task {
            try? await Task.sleep(for: .milliseconds(200))
            action()
        }
    }
}

struct ActionTile: View {
    let title: String
    let detail: String
    var isOn = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(Theme.text(13, .medium))
                    .foregroundStyle(isOn ? Theme.accent : Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Text(detail)
                    .font(Theme.text(11))
                    .foregroundStyle(Theme.tertiary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
        }
        .buttonStyle(TileButtonStyle())
    }
}

private struct TileButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .card(fill: configuration.isPressed ? Theme.controlPressed : Theme.surface)
            .contentShape(Rectangle())
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}
