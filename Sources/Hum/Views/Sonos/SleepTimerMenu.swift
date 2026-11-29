import SwiftUI

struct SleepTimerMenu: View {
    @Environment(SpeakerStore.self) private var store
    @Environment(SleepTimer.self) private var sleepTimer

    private var endDate: Date? { sleepTimer.endDate ?? store.speakerSleepTimerEnd }

    var body: some View {
        Menu {
            Section("Fade out and stop in") {
                ForEach(SleepTimer.presets, id: \.self) { minutes in
                    Button("\(minutes) minutes") { sleepTimer.start(minutes: minutes, store: store) }
                }
            }
            if endDate != nil {
                Divider()
                Button("Cancel Sleep Timer") {
                    sleepTimer.cancel(store: store)
                    store.cancelSpeakerSleepTimers()
                }
            }
            Divider()
            Text("Runs on the speaker, so it works even if your Mac sleeps")
        } label: {
            label
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .help("Sleep timer")
    }

    private var label: some View {
        HStack(spacing: 5) {
            Image(systemName: "moon.fill")
                .font(.system(size: 10))
            if let endDate {
                Text(timerInterval: Date()...max(endDate, Date()), countsDown: true)
                    .monospacedDigit()
            } else {
                Text("Sleep")
            }
        }
        .font(Theme.text(12, .medium))
        .foregroundStyle(endDate == nil ? Theme.ink : .white)
        .padding(.horizontal, 10)
        .frame(minHeight: 26)
        .background(endDate == nil ? Theme.control : Theme.accent, in: RoundedRectangle(cornerRadius: Theme.controlRadius, style: .continuous))
    }
}
