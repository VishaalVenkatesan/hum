import ServiceManagement
import SwiftUI

struct DeckSection: View {
    @Environment(AppController.self) private var app
    @AppStorage(Preferences.hotKeysEnabled) private var hotKeysEnabled = true
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Deck")
            VStack(spacing: 0) {
                toggleRow(Toggle("Open at login", isOn: Binding(get: { launchAtLogin }, set: setLaunchAtLogin)))
                CardDivider()
                toggleRow(Toggle("Keyboard shortcuts", isOn: $hotKeysEnabled))
                if hotKeysEnabled {
                    ForEach(app.hotKeys, id: \.label) { hotKey in
                        CardDivider()
                        ShortcutRow(label: hotKey.label, shortcut: hotKey.shortcutLabel)
                    }
                }
            }
            .card()
            HStack {
                Spacer()
                Button("Quit Deck") { NSApplication.shared.terminate(nil) }
                    .buttonStyle(DeckButtonStyle(kind: .danger))
                    .keyboardShortcut("q")
            }
        }
    }

    private func toggleRow(_ toggle: Toggle<Text>) -> some View {
        toggle
            .toggleStyle(DeckToggleStyle())
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
    }

    private func setLaunchAtLogin(_ value: Bool) {
        do {
            if value {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            NSSound.beep()
        }
        launchAtLogin = SMAppService.mainApp.status == .enabled
    }
}

private struct ShortcutRow: View {
    let label: String
    let shortcut: String

    var body: some View {
        HStack {
            Text(label)
                .font(Theme.text(13))
            Spacer()
            Text(shortcut)
                .font(Theme.text(12, .medium))
                .foregroundStyle(Theme.secondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Theme.control, in: RoundedRectangle(cornerRadius: 5, style: .continuous))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
    }
}
