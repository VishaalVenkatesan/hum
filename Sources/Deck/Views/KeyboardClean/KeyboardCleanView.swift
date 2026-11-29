import SwiftUI

struct KeyboardCleanView: View {
    let endsAt: Date
    let onDone: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.82)
            VStack(spacing: 18) {
                Image(systemName: "keyboard")
                    .font(.system(size: 64, weight: .light))
                    .foregroundStyle(Theme.ink)
                Text("Keyboard locked")
                    .font(Theme.text(28, .semibold))
                    .foregroundStyle(Theme.ink)
                Text("Wipe away. Keys and media keys do nothing until you click Done.")
                    .font(Theme.text(15))
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                Button(action: onDone) {
                    Text("Done")
                        .font(Theme.text(15, .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 140, height: 40)
                        .background(Theme.accent, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressableStyle())
                .padding(.top, 8)
                HStack(spacing: 4) {
                    Text("Unlocks on its own in")
                    Text(timerInterval: Date()...max(endsAt, Date()), countsDown: true)
                        .monospacedDigit()
                }
                .font(Theme.text(12))
                .foregroundStyle(Theme.tertiary)
                .padding(.top, 4)
            }
            .padding(40)
        }
        .ignoresSafeArea()
        .environment(\.colorScheme, .dark)
    }
}
