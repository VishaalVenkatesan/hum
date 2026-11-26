import SwiftUI

struct ClaudePage: View {
    @Environment(ClaudeAlertCenter.self) private var alerts

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SessionBoardView()
                AlertSettingsSection()
                if alerts.soundEnabled {
                    SoundPackSection()
                }
                TestSection()
            }
            .padding(12)
        }
        .scrollIndicators(.never)
        .frame(maxHeight: 640)
        .fixedSize(horizontal: false, vertical: true)
    }
}

private struct AlertSettingsSection: View {
    @Environment(ClaudeAlertCenter.self) private var alerts

    var body: some View {
        @Bindable var alerts = alerts
        VStack(alignment: .leading, spacing: 8) {
            BrutalHeader(title: "Alerts")
            VStack(spacing: 0) {
                Toggle("Chime", isOn: $alerts.soundEnabled)
                    .toggleStyle(BrutalToggleStyle())
                    .padding(10)
                Rectangle().fill(Brutal.line).frame(height: Brutal.hairline)
                Toggle("Popup", isOn: $alerts.popupsEnabled)
                    .toggleStyle(BrutalToggleStyle())
                    .padding(10)
            }
            .brutalBox()
            Text("PING ON DONE ONLY IF CLAUDE WORKED")
                .font(Brutal.label(10))
                .foregroundStyle(Brutal.dim)
                .padding(.top, 4)
            BrutalSegmented(options: QuietThreshold.allCases, selection: $alerts.quietThreshold, title: \.title)
            BrutalNote(text: "Permission prompts, questions and errors always ping. Click a popup to jump to that terminal. Popups never pile up in Notification Center.")
        }
    }
}

private struct SoundPackSection: View {
    @Environment(ClaudeAlertCenter.self) private var alerts

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 3)

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            BrutalHeader(title: "Chime sound", trailing: "TAP TO HEAR")
            LazyVGrid(columns: columns, spacing: 0) {
                ForEach(ClaudeSoundPack.allCases) { pack in
                    let selected = pack == alerts.soundPack
                    Button {
                        alerts.soundPack = pack
                    } label: {
                        Text(pack.title)
                            .font(Brutal.label(11))
                            .textCase(.uppercase)
                            .frame(maxWidth: .infinity, minHeight: 34)
                            .foregroundStyle(selected ? Brutal.background : Brutal.ink)
                            .background(selected ? Brutal.accent : .clear)
                            .overlay(Rectangle().strokeBorder(Brutal.line, lineWidth: Brutal.hairline))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .overlay(Rectangle().strokeBorder(Brutal.line, lineWidth: Brutal.border))
            BrutalNote(text: "1 chime = done · 2 = needs you · 3 = error.")
        }
    }
}

private struct TestSection: View {
    @Environment(ClaudeAlertCenter.self) private var alerts

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            BrutalHeader(title: "Test")
            HStack(spacing: 8) {
                Button("Done") { alerts.test(.done) }
                Button("Permit") { alerts.test(.permission) }
                Button("Ask") { alerts.test(.question) }
                Button("Error") { alerts.test(.failed) }
            }
            .buttonStyle(BrutalButtonStyle())
        }
    }
}
