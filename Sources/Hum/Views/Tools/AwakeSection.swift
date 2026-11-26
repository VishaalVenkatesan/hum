import SwiftUI

struct AwakeSection: View {
    @Environment(KeepAwake.self) private var awake

    var body: some View {
        @Bindable var awake = awake
        VStack(alignment: .leading, spacing: 8) {
            BrutalHeader(title: "Keep awake", trailing: trailing)
            BrutalSegmented(
                options: AwakeDuration.allCases,
                selection: Binding(get: { awake.duration }, set: { awake.apply($0) }),
                title: \.title
            )
            Toggle("Keep screen on too", isOn: $awake.keepScreenOn)
                .toggleStyle(BrutalToggleStyle())
                .padding(10)
                .brutalBox()
            BrutalNote(text: "Stops the Mac sleeping while a long Claude run or download finishes. ⌃⌥A toggles it.")
        }
    }

    private var trailing: String? {
        guard awake.isActive else { return nil }
        guard let endsAt = awake.endsAt else { return "ON · NO LIMIT" }
        return "UNTIL \(endsAt.formatted(date: .omitted, time: .shortened))"
    }
}
