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
            SectionHeader(title: "Alerts")
            VStack(spacing: 0) {
                Toggle("Chime", isOn: $alerts.soundEnabled)
                    .toggleStyle(HumToggleStyle())
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                CardDivider()
                Toggle("Popup", isOn: $alerts.popupsEnabled)
                    .toggleStyle(HumToggleStyle())
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
            }
            .card()
            SectionHeader(title: "Chime on done only if Claude worked")
                .padding(.top, 8)
            SegmentedPicker(options: QuietThreshold.allCases, selection: $alerts.quietThreshold, title: \.title)
            FootnoteText(text: "Permission prompts, questions and errors always ping. Click a popup to jump to that terminal. Popups never pile up in Notification Center.")
        }
    }
}

private struct SoundPackSection: View {
    @Environment(ClaudeAlertCenter.self) private var alerts

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 3)

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Chime sound", trailing: "Tap to hear")
            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(ClaudeSoundPack.allCases) { pack in
                    let selected = pack == alerts.soundPack
                    Button {
                        alerts.soundPack = pack
                    } label: {
                        Text(pack.title)
                            .font(Theme.text(12, selected ? .semibold : .regular))
                            .frame(maxWidth: .infinity, minHeight: 32)
                            .foregroundStyle(selected ? .white : Theme.ink)
                            .background(selected ? Theme.accent : Theme.control, in: RoundedRectangle(cornerRadius: Theme.controlRadius, style: .continuous))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            FootnoteText(text: "1 chime = done · 2 = needs you · 3 = error.")
        }
    }
}

private struct TestSection: View {
    @Environment(ClaudeAlertCenter.self) private var alerts

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Test")
            HStack(spacing: 8) {
                Button("Done") { alerts.test(.done) }
                Button("Permission") { alerts.test(.permission) }
                Button("Question") { alerts.test(.question) }
                Button("Error") { alerts.test(.failed) }
            }
            .buttonStyle(HumButtonStyle())
        }
    }
}
