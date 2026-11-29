import AppKit

@MainActor
final class ClaudeAlertPlayer {
    private var queue: [Int] = []
    private var isPlaying = false

    private static let chimeGap: Duration = .milliseconds(260)
    private static let itemGap: Duration = .milliseconds(700)
    private static let sound = NSSound.Name("Purr")

    func play(chimes: Int) {
        guard chimes > 0 else { return }
        queue.append(chimes)
        guard !isPlaying else { return }
        Task { await drain() }
    }

    private func drain() async {
        isPlaying = true
        defer { isPlaying = false }
        while !queue.isEmpty {
            let count = queue.removeFirst()
            for index in 0..<count {
                NSSound(named: Self.sound)?.play()
                if index < count - 1 {
                    try? await Task.sleep(for: Self.chimeGap)
                }
            }
            try? await Task.sleep(for: Self.itemGap)
        }
    }
}
