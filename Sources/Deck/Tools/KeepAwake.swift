import Foundation
import IOKit.pwr_mgt
import Observation

enum AwakeDuration: Int, CaseIterable, Identifiable {
    case off = 0
    case thirtyMinutes = 30
    case oneHour = 60
    case threeHours = 180
    case indefinitely = -1

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .off: "Off"
        case .thirtyMinutes: "30m"
        case .oneHour: "1h"
        case .threeHours: "3h"
        case .indefinitely: "∞"
        }
    }
}

@MainActor
@Observable
final class KeepAwake {
    private(set) var duration: AwakeDuration = .off
    private(set) var endsAt: Date?
    var keepScreenOn = false {
        didSet { if duration != .off { apply(duration) } }
    }

    @ObservationIgnored private var assertion: IOPMAssertionID = 0
    @ObservationIgnored private var expiry: Task<Void, Never>?

    var isActive: Bool { duration != .off }

    func apply(_ next: AwakeDuration) {
        release()
        duration = next
        guard next != .off else { return }
        let type = (keepScreenOn ? kIOPMAssertionTypePreventUserIdleDisplaySleep : kIOPMAssertionTypePreventUserIdleSystemSleep) as CFString
        let created = IOPMAssertionCreateWithName(type, IOPMAssertionLevel(kIOPMAssertionLevelOn), "Deck keep awake" as CFString, &assertion)
        guard created == kIOReturnSuccess else {
            duration = .off
            return
        }
        guard next != .indefinitely else { return }
        let end = Date().addingTimeInterval(TimeInterval(next.rawValue * 60))
        endsAt = end
        expiry = Task { [weak self] in
            try? await Task.sleep(for: .seconds(end.timeIntervalSinceNow))
            guard !Task.isCancelled else { return }
            self?.apply(.off)
        }
    }

    private func release() {
        expiry?.cancel()
        expiry = nil
        endsAt = nil
        if assertion != 0 {
            IOPMAssertionRelease(assertion)
            assertion = 0
        }
    }
}
