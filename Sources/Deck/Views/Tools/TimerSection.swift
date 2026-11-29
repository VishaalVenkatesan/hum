import SwiftUI

struct TimerSection: View {
    @Environment(FocusTimer.self) private var timer
    @State private var customMinutes = 10

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Timer")
            VStack(spacing: 12) {
                if let endsAt = timer.endsAt {
                    Text(timerInterval: Date()...max(endsAt, Date()), countsDown: true)
                        .font(Theme.numeric(44, .light))
                        .foregroundStyle(Theme.ink)
                    Text(timer.label ?? "")
                        .font(Theme.text(12))
                        .foregroundStyle(Theme.secondary)
                    Button("Stop", action: timer.cancel)
                        .buttonStyle(DeckButtonStyle(kind: .danger))
                } else {
                    Text("--:--")
                        .font(Theme.numeric(44, .light))
                        .foregroundStyle(Theme.tertiary)
                    HStack(spacing: 8) {
                        ForEach(FocusTimer.presets, id: \.self) { minutes in
                            Button("\(minutes)m") { timer.start(minutes: minutes) }
                                .buttonStyle(DeckButtonStyle())
                        }
                    }
                    HStack(spacing: 8) {
                        Stepper(value: $customMinutes, in: 1...240) {
                            Text("\(customMinutes) min")
                                .font(Theme.numeric(13))
                        }
                        Spacer()
                        Button("Start") { timer.start(minutes: customMinutes) }
                            .buttonStyle(DeckButtonStyle(kind: .primary))
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(14)
            .card()
            FootnoteText(text: "Countdown shows in the menu bar. Chime and banner when it ends.")
        }
    }
}
