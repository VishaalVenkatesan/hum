import SwiftUI

struct WindowPlacementSection: View {
    @Environment(WindowPlacer.self) private var placer

    var body: some View {
        @Bindable var placer = placer
        VStack(alignment: .leading, spacing: 8) {
            BrutalHeader(title: "Open new windows on")
            BrutalSegmented(options: WindowTarget.allCases, selection: $placer.target, title: \.title)
            if placer.target != .anywhere && !placer.isTrusted {
                HStack(spacing: 8) {
                    BrutalNote(text: "Needs Accessibility access.")
                    Spacer(minLength: 8)
                    Button("Allow", action: placer.requestAccess)
                        .buttonStyle(BrutalButtonStyle(kind: .primary))
                }
            }
        }
        .onAppear(perform: placer.refresh)
    }
}
