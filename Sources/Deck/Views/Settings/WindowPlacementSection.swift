import SwiftUI

struct WindowPlacementSection: View {
    @Environment(WindowPlacer.self) private var placer

    var body: some View {
        @Bindable var placer = placer
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Open new windows on")
            SegmentedPicker(options: WindowTarget.allCases, selection: $placer.target, title: \.title)
            if placer.target != .anywhere && !placer.isTrusted {
                HStack(spacing: 8) {
                    FootnoteText(text: "Needs Accessibility access.")
                    Spacer(minLength: 8)
                    Button("Allow", action: placer.requestAccess)
                        .buttonStyle(DeckButtonStyle(kind: .primary))
                }
            }
        }
        .onAppear(perform: placer.refresh)
    }
}
