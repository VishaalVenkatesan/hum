import SwiftUI

struct AwakeSection: View {
    @Environment(KeepAwake.self) private var awake

    var body: some View {
        @Bindable var awake = awake
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Keep awake", trailing: trailing)
            SegmentedPicker(
                options: AwakeDuration.allCases,
                selection: Binding(get: { awake.duration }, set: { awake.apply($0) }),
                title: \.title
            )
            Toggle("Keep screen on too", isOn: $awake.keepScreenOn)
                .toggleStyle(DeckToggleStyle())
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .card()
            FootnoteText(text: "Stops the Mac sleeping while a long Claude run or download finishes. ⌃⌥A toggles it.")
        }
    }

    private var trailing: String? {
        guard awake.isActive else { return nil }
        guard let endsAt = awake.endsAt else { return "On · no limit" }
        return "Until \(endsAt.formatted(date: .omitted, time: .shortened))"
    }
}
