import SwiftUI

struct SonosPreferencesCard: View {
    @AppStorage(Preferences.showTrackInMenuBar) private var showTrack = true
    @AppStorage(Preferences.mediaKeysEnabled) private var mediaKeysEnabled = true
    @AppStorage(Preferences.callBehavior) private var callBehavior = CallBehavior.lower

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(spacing: 0) {
                toggleRow(Toggle("Song in menu bar", isOn: $showTrack))
                CardDivider()
                toggleRow(Toggle("Media keys and Control Center", isOn: $mediaKeysEnabled))
            }
            .card()
            SectionHeader(title: "On a call")
                .padding(.top, 8)
            SegmentedPicker(options: CallBehavior.allCases, selection: $callBehavior, title: \.shortTitle)
        }
    }

    private func toggleRow(_ toggle: Toggle<Text>) -> some View {
        toggle
            .toggleStyle(DeckToggleStyle())
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
    }
}
