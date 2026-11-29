import SwiftUI

struct ClaudePage: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                UsageSection()
                AlertSettingsSection()
            }
            .padding(12)
        }
        .scrollIndicators(.never)
        .frame(maxHeight: .infinity)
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
                    .toggleStyle(DeckToggleStyle())
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                CardDivider()
                Toggle("Popup", isOn: $alerts.popupsEnabled)
                    .toggleStyle(DeckToggleStyle())
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
            }
            .card()
            SectionHeader(title: "Chime on done only if Claude worked")
                .padding(.top, 8)
            SegmentedPicker(options: QuietThreshold.allCases, selection: $alerts.quietThreshold, title: \.title)
            FootnoteText(text: "Questions, permission prompts and errors always alert. Click a popup to jump to that terminal. Chimes stay silent from 9 pm to 12 pm; popups still show.")
        }
    }
}
