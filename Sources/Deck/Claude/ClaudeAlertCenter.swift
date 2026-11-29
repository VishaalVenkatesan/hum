import Foundation
import Observation

enum QuietThreshold: Int, CaseIterable, Identifiable {
    case always = 0
    case fifteenSeconds = 15
    case oneMinute = 60
    case threeMinutes = 180

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .always: "Always"
        case .fifteenSeconds: "15s"
        case .oneMinute: "1m"
        case .threeMinutes: "3m"
        }
    }
}

@MainActor
@Observable
final class ClaudeAlertCenter {
    let board = ClaudeSessionBoard()

    @ObservationIgnored private let player = ClaudeAlertPlayer()
    @ObservationIgnored private var observer: NSObjectProtocol?
    @ObservationIgnored var present: (@MainActor (Toast) -> Void)?

    private static let testSessionID = "deck-test"

    var soundEnabled: Bool = UserDefaults.standard.object(forKey: Preferences.claudeSound) as? Bool ?? true {
        didSet { UserDefaults.standard.set(soundEnabled, forKey: Preferences.claudeSound) }
    }

    var soundPack: ClaudeSoundPack = ClaudeSoundPack(rawValue: UserDefaults.standard.string(forKey: Preferences.claudeSoundPack) ?? "") ?? .glass {
        didSet {
            UserDefaults.standard.set(soundPack.rawValue, forKey: Preferences.claudeSoundPack)
            player.play(chimes: 1, pack: soundPack)
        }
    }

    var quietThreshold: QuietThreshold = QuietThreshold(rawValue: UserDefaults.standard.integer(forKey: Preferences.claudeQuietThreshold)) ?? .always {
        didSet { UserDefaults.standard.set(quietThreshold.rawValue, forKey: Preferences.claudeQuietThreshold) }
    }

    var popupsEnabled: Bool = UserDefaults.standard.object(forKey: Preferences.claudeBanners) as? Bool ?? true {
        didSet { UserDefaults.standard.set(popupsEnabled, forKey: Preferences.claudeBanners) }
    }

    func start() {
        guard observer == nil else { return }
        observer = DistributedNotificationCenter.default().addObserver(
            forName: ClaudeEvent.notificationName,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let event = ClaudeEvent(userInfo: notification.userInfo) else { return }
            MainActor.assumeIsolated { self?.handle(event) }
        }
    }

    func test(_ kind: ClaudeEventKind) {
        handle(ClaudeEvent(kind: kind, project: "deck-test", sessionID: Self.testSessionID), force: true)
    }

    func jump(to id: String) {
        guard let session = board.session(id: id) else { return }
        TerminalJumper.jump(to: session.terminal)
    }

    private func handle(_ event: ClaudeEvent, force: Bool = false) {
        guard let session = board.apply(event), let body = event.kind.bannerBody else { return }
        if !force, case .done(_, let took?) = session.state, took < TimeInterval(quietThreshold.rawValue) { return }
        if popupsEnabled { present?(toast(for: session, kind: event.kind, body: body)) }
        if soundEnabled { player.play(chimes: event.kind.chimeCount, pack: soundPack) }
    }

    private func toast(for session: ClaudeSession, kind: ClaudeEventKind, body: String) -> Toast {
        let tone: Toast.Tone = kind == .done ? .good : .alert
        let tag: String = switch kind {
        case .done: "Done"
        case .question: "Question"
        case .failed: "Error"
        default: "Permission"
        }
        let id = session.id
        var action: (@MainActor () -> Void)?
        if session.terminal != ClaudeTerminal.none {
            action = { [weak self] in
                self?.jump(to: id)
            }
        }
        return Toast(
            tag: tag,
            title: session.project,
            body: body,
            tone: tone,
            lifetime: kind == .done ? .seconds(6) : .seconds(15),
            action: action
        )
    }
}
