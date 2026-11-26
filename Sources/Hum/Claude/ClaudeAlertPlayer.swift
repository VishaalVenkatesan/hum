import AppKit

@MainActor
final class ClaudeAlertPlayer {
    private var queue: [(count: Int, pack: ClaudeSoundPack)] = []
    private var isPlaying = false

    private static let chimeGap: Duration = .milliseconds(260)
    private static let itemGap: Duration = .milliseconds(700)

    func play(chimes: Int, pack: ClaudeSoundPack) {
        guard chimes > 0 else { return }
        queue.append((chimes, pack))
        guard !isPlaying else { return }
        Task { await drain() }
    }

    private func drain() async {
        isPlaying = true
        defer { isPlaying = false }
        while !queue.isEmpty {
            let item = queue.removeFirst()
            for index in 0..<item.count {
                NSSound(named: item.pack.soundName)?.play()
                if index < item.count - 1 {
                    try? await Task.sleep(for: Self.chimeGap)
                }
            }
            try? await Task.sleep(for: Self.itemGap)
        }
    }
}
