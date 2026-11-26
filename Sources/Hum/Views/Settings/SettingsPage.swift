import ServiceManagement
import SwiftUI

struct SettingsPage: View {
    @Environment(AppController.self) private var app
    @AppStorage(Preferences.showTrackInMenuBar) private var showTrack = true
    @AppStorage(Preferences.hotKeysEnabled) private var hotKeysEnabled = true
    @AppStorage(Preferences.mediaKeysEnabled) private var mediaKeysEnabled = true
    @AppStorage(Preferences.callBehavior) private var callBehavior = CallBehavior.lower
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    BrutalHeader(title: "General")
                    VStack(spacing: 0) {
                        row(Toggle("Song in menu bar", isOn: $showTrack))
                        divider
                        row(Toggle("Media keys & Control Center", isOn: $mediaKeysEnabled))
                        divider
                        row(Toggle("Open at login", isOn: Binding(get: { launchAtLogin }, set: setLaunchAtLogin)))
                    }
                    .brutalBox()
                }

                WindowPlacementSection()

                VStack(alignment: .leading, spacing: 8) {
                    BrutalHeader(title: "On a call")
                    BrutalSegmented(options: CallBehavior.allCases, selection: $callBehavior, title: \.shortTitle)
                }

                VStack(alignment: .leading, spacing: 8) {
                    BrutalHeader(title: "Shortcuts")
                    VStack(spacing: 0) {
                        row(Toggle("Keyboard shortcuts", isOn: $hotKeysEnabled))
                        if hotKeysEnabled {
                            ForEach(app.hotKeys, id: \.label) { hotKey in
                                divider
                                HStack {
                                    Text(hotKey.label)
                                        .font(Brutal.mono(11))
                                    Spacer()
                                    Text("\(HotKey.modifierSymbols)\(hotKey.keyLabel)")
                                        .font(Brutal.label(11))
                                        .foregroundStyle(Brutal.dim)
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                            }
                        }
                    }
                    .brutalBox()
                }

                Button("Quit Hum") { NSApplication.shared.terminate(nil) }
                    .buttonStyle(BrutalButtonStyle(kind: .danger))
                    .keyboardShortcut("q")
            }
            .padding(12)
        }
        .scrollIndicators(.never)
        .frame(maxHeight: 620)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var divider: some View {
        Rectangle().fill(Brutal.line).frame(height: Brutal.hairline)
    }

    private func row(_ toggle: Toggle<Text>) -> some View {
        toggle
            .toggleStyle(BrutalToggleStyle())
            .padding(10)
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
