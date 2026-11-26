import AppKit
import Observation

@MainActor
@Observable
final class FocusTimer {
    private(set) var endsAt: Date?
    private(set) var label: String?

    @ObservationIgnored private var task: Task<Void, Never>?
    @ObservationIgnored var onFinish: (@MainActor (String) -> Void)?

    static let presets = [5, 15, 25, 50]

    var isRunning: Bool { endsAt != nil }

    func start(minutes: Int, label: String? = nil) {
        cancel()
        let end = Date().addingTimeInterval(TimeInterval(minutes * 60))
        endsAt = end
        self.label = label ?? "\(minutes) min timer"
        task = Task { [weak self] in
            try? await Task.sleep(for: .seconds(end.timeIntervalSinceNow))
            guard !Task.isCancelled else { return }
            self?.finish()
        }
    }

    func cancel() {
        task?.cancel()
        task = nil
        endsAt = nil
        label = nil
    }

    private func finish() {
        let title = label ?? "Timer"
        endsAt = nil
        label = nil
        task = nil
        NSSound(named: "Hero")?.play()
        onFinish?(title)
    }
}
