import SwiftUI

struct TimerSection: View {
    @Environment(FocusTimer.self) private var timer
    @State private var customMinutes = 10

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            BrutalHeader(title: "Timer")
            VStack(spacing: 12) {
                if let endsAt = timer.endsAt {
                    Text(timerInterval: Date()...max(endsAt, Date()), countsDown: true)
                        .font(Brutal.mono(44, .bold))
                        .foregroundStyle(Brutal.accent)
                        .monospacedDigit()
                    Text((timer.label ?? "").uppercased())
                        .font(Brutal.label(10))
                        .foregroundStyle(Brutal.dim)
                    Button("Stop", action: timer.cancel)
                        .buttonStyle(BrutalButtonStyle(kind: .danger))
                } else {
                    Text("--:--")
                        .font(Brutal.mono(44, .bold))
                        .foregroundStyle(Brutal.dim)
                    HStack(spacing: 8) {
                        ForEach(FocusTimer.presets, id: \.self) { minutes in
                            Button("\(minutes)m") { timer.start(minutes: minutes) }
                                .buttonStyle(BrutalButtonStyle(kind: .primary))
                        }
                    }
                    HStack(spacing: 8) {
                        Stepper(value: $customMinutes, in: 1...240) {
                            Text("\(customMinutes) MIN")
                                .font(Brutal.label(11))
                        }
                        Spacer()
                        Button("Start") { timer.start(minutes: customMinutes) }
                            .buttonStyle(BrutalButtonStyle())
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(14)
            .brutalBox()
            BrutalNote(text: "Countdown shows in the menu bar. Chime and banner when it ends.")
        }
    }
}
