import Carbon.HIToolbox
import UserNotifications
import Observation

@MainActor
@Observable
final class AppController {
    let store = SpeakerStore()
    let artwork = ArtworkLoader()
    let sleepTimer = SleepTimer()
    let lyrics = LyricsService()
    let callMonitor = CallMonitor()
    let claudeAlerts = ClaudeAlertCenter()
    let keepAwake = KeepAwake()
    let ports = PortScanner()
    let system = SystemToggles()
    let stats = SystemStats()
    let network = NetworkInfo()
    let clipboard = ClipboardHistory()
    let timer = FocusTimer()
    let windows = WindowPlacer()
    let agenda = AgendaStore()
    let audio = AudioDevices()
    let storage = StorageCleaner()
    let usage = ClaudeUsageStore()
    private(set) var micMutedFrom: Int?
    private(set) var lastPickedColor: String?

    @ObservationIgnored private let hud = HUDController()
    @ObservationIgnored private let toasts = ToastController()
    @ObservationIgnored private let keyboardClean = KeyboardCleanController()
    @ObservationIgnored private let nowPlayingBridge = NowPlayingBridge()
    @ObservationIgnored private var didStart = false
    @ObservationIgnored private var callSnapshot: CallSnapshot?
    @ObservationIgnored private var callEndTask: Task<Void, Never>?

    private enum CallSnapshot {
        case lowered([SonosMember: Int])
        case paused([SonosGroup])
    }

    private static let volumeStep = 4
    private static let duckFraction = 0.25

    func start() {
        guard !didStart else { return }
        didStart = true
        store.startPolling()
        callMonitor.start()
        claudeAlerts.present = { [weak self] toast in self?.toasts.show(toast) }
        timer.onFinish = { [weak self] label in
            self?.toasts.show(Toast(tag: "Timer", title: "Time's up", body: label, tone: .info, lifetime: .seconds(20), action: nil))
        }
        claudeAlerts.start()
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        clipboard.start()
        windows.start()
        agenda.present = { [weak self] toast in self?.toasts.show(toast) }
        agenda.start()
    }

    func setHotKeys(enabled: Bool) {
        if enabled {
            HotKeyCenter.shared.register(hotKeys)
        } else {
            HotKeyCenter.shared.unregisterAll()
        }
    }

    func setMediaKeys(enabled: Bool) {
        nowPlayingBridge.setEnabled(enabled, handlers: RemoteHandlers(
            play: { [weak self] in self?.setPlaying(true) },
            pause: { [weak self] in self?.setPlaying(false) },
            toggle: { [weak self] in self?.togglePlayback() },
            next: { [weak self] in self?.skip(forward: true) },
            previous: { [weak self] in self?.skip(forward: false) },
            seek: { [weak self] position in
                guard let self, let group = store.heroGroup else { return }
                store.seek(group, to: position)
            }
        ))
        Task { await syncNowPlaying() }
    }

    func syncNowPlaying() async {
        guard nowPlayingBridge.isEnabled else { return }
        let group = store.heroGroup
        let nowPlaying = group.flatMap { store.nowPlaying[$0.id] }
        if let url = nowPlaying?.artURL {
            await artwork.load(url)
        }
        nowPlayingBridge.update(
            title: nowPlaying?.title ?? group?.name,
            artist: nowPlaying?.artist ?? group.map { "on \($0.name)" },
            album: nowPlaying?.album,
            nowPlaying: nowPlaying,
            image: artwork.artwork(for: nowPlaying?.artURL)?.image
        )
    }

    func handleCall(active: Bool, behavior: CallBehavior) {
        callEndTask?.cancel()
        if active {
            guard callSnapshot == nil, behavior != .off, store.anyPlaying else { return }
            switch behavior {
            case .lower:
                callSnapshot = .lowered(store.duckPlaying(to: Self.duckFraction))
                hud.show(symbol: "phone.fill", title: "On a call — music lowered")
            case .pause:
                callSnapshot = .paused(store.pausePlaying())
                hud.show(symbol: "phone.fill", title: "On a call — music paused")
            case .off:
                break
            }
            return
        }

        guard let snapshot = callSnapshot else { return }
        callEndTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled, let self else { return }
            switch snapshot {
            case .lowered(let originals): store.restoreVolumes(originals)
            case .paused(let groups): store.resume(groups)
            }
            callSnapshot = nil
            hud.show(symbol: "music.note", title: "Call ended — welcome back")
        }
    }

    var hotKeys: [HotKey] {
        [
            HotKey(keyCode: kVK_UpArrow, label: "Volume up") { [weak self] in self?.nudgeVolume(by: Self.volumeStep) },
            HotKey(keyCode: kVK_DownArrow, label: "Volume down") { [weak self] in self?.nudgeVolume(by: -Self.volumeStep) },
            HotKey(keyCode: kVK_Space, label: "Play / pause") { [weak self] in self?.togglePlayback() },
            HotKey(keyCode: kVK_RightArrow, label: "Next track") { [weak self] in self?.skip(forward: true) },
            HotKey(keyCode: kVK_LeftArrow, label: "Previous track") { [weak self] in self?.skip(forward: false) },
            HotKey(keyCode: kVK_ANSI_M, label: "Mute all") { [weak self] in self?.toggleMuteAll() },
            HotKey(keyCode: kVK_ANSI_D, label: "Swap main display") { [weak self] in self?.toggleMainDisplay() },
            HotKey(keyCode: kVK_ANSI_N, label: "Clear notifications") { [weak self] in self?.clearNotifications() },
            HotKey(keyCode: kVK_ANSI_A, label: "Keep awake on / off") { [weak self] in self?.toggleKeepAwake() },
            HotKey(keyCode: kVK_ANSI_C, label: "Pick a color") { [weak self] in self?.pickColor() },
            HotKey(keyCode: kVK_ANSI_K, label: "Mute microphone") { [weak self] in self?.toggleMic() },
            HotKey(keyCode: kVK_ANSI_L, label: "Lock screen") { Task { await QuickCommands.lockScreen() } },
            HotKey(keyCode: kVK_ANSI_T, label: "Copy text from screen") { [weak self] in self?.copyTextFromScreen() }
        ] + SnapLayout.allCases.map { layout in
            HotKey(keyCode: layout.keyCode, label: "Window: \(layout.title.lowercased())", modifiers: HotKey.windowModifiers) { [weak self] in self?.snap(layout) }
        }
    }

    func toggleMainDisplay() {
        switch DisplayArranger.toggleMainDisplay() {
        case .laptopMain: hud.show(symbol: "laptopcomputer", title: "Laptop is the main display")
        case .externalMain: hud.show(symbol: "display", title: "Monitor is the main display")
        case .singleDisplay: hud.show(symbol: "display.trianglebadge.exclamationmark", title: "Only one display connected")
        case .failed: hud.show(symbol: "exclamationmark.triangle.fill", title: "Couldn't change displays")
        }
    }

    func toggleKeepAwake() {
        keepAwake.apply(keepAwake.isActive ? .off : .indefinitely)
        hud.show(symbol: keepAwake.isActive ? "cup.and.saucer.fill" : "moon.zzz.fill", title: keepAwake.isActive ? "Staying awake" : "Sleep allowed again")
    }

    func pickColor() {
        Task {
            guard let hex = await ColorPicker.pick() else { return }
            lastPickedColor = hex
            hud.show(symbol: "eyedropper.full", title: "\(hex) copied")
        }
    }

    func cleanKeyboard() {
        switch keyboardClean.start() {
        case .locked: break
        case .needsAccessibility:
            Accessibility.requestAccess()
            hud.show(symbol: "lock.fill", title: "Allow Deck in Accessibility settings")
        case .needsInputMonitoring:
            hud.show(symbol: "lock.fill", title: "Allow Deck in Input Monitoring settings")
        case .failed: hud.show(symbol: "exclamationmark.triangle.fill", title: "Couldn't lock the keyboard")
        }
    }

    func copyTextFromScreen() {
        Task {
            switch await ScreenText.captureAndCopy() {
            case .copied(let lines): hud.show(symbol: "text.viewfinder", title: lines == 1 ? "Copied 1 line" : "Copied \(lines) lines")
            case .nothingFound: hud.show(symbol: "text.viewfinder", title: "No text found")
            case .cancelled: break
            case .failed: hud.show(symbol: "exclamationmark.triangle.fill", title: "Couldn't read the screen")
            }
        }
    }

    func snap(_ layout: SnapLayout) {
        switch WindowSnapper.snap(layout) {
        case .snapped: break
        case .needsPermission:
            Accessibility.requestAccess()
            hud.show(symbol: "lock.fill", title: "Allow Deck in Accessibility settings")
        case .noWindow: hud.show(symbol: "macwindow", title: "No window to move")
        }
    }

    func toggleMic() {
        Task {
            if let previous = micMutedFrom {
                await QuickCommands.setInputVolume(previous)
                micMutedFrom = nil
                hud.show(symbol: "mic.fill", title: "Microphone on")
            } else {
                micMutedFrom = await QuickCommands.inputVolume() ?? 75
                await QuickCommands.setInputVolume(0)
                hud.show(symbol: "mic.slash.fill", title: "Microphone muted")
            }
        }
    }

    func makeClipboardPlain() {
        let done = clipboard.makePlainText()
        hud.show(symbol: done ? "textformat" : "doc.on.clipboard", title: done ? "Clipboard is plain text" : "No text on clipboard")
    }

    func ejectAll() {
        let count = system.ejectAll()
        hud.show(symbol: "eject.fill", title: count == 0 ? "Nothing to eject" : "Ejected \(count) disk\(count == 1 ? "" : "s")")
    }

    func clearNotifications() {
        Task {
            switch await NotificationCleaner.clearAll() {
            case .cleared(0): hud.show(symbol: "bell", title: "No notifications to clear")
            case .cleared: hud.show(symbol: "bell.slash.fill", title: "Notifications cleared")
            case .needsPermission: hud.show(symbol: "lock.fill", title: "Allow Deck in Accessibility settings")
            case .failed: hud.show(symbol: "exclamationmark.triangle.fill", title: "Couldn't clear notifications")
            }
        }
    }

    private func nudgeVolume(by delta: Int) {
        guard !store.allMembers.isEmpty else { return }
        let level = store.nudgeAllVolume(by: delta)
        hud.show(symbol: Self.volumeSymbol(for: level), level: level)
    }

    private func setPlaying(_ playing: Bool) {
        guard let group = store.heroGroup, store.isPlaying(group) != playing else { return }
        store.togglePlayback(group)
    }

    private func togglePlayback() {
        guard let group = store.heroGroup else { return }
        let wasPlaying = store.isPlaying(group)
        store.togglePlayback(group)
        hud.show(symbol: wasPlaying ? "pause.fill" : "play.fill", title: store.nowPlaying[group.id]?.headline ?? group.name)
    }

    private func skip(forward: Bool) {
        guard let group = store.heroGroup else { return }
        forward ? store.next(group) : store.previous(group)
        hud.show(symbol: forward ? "forward.fill" : "backward.fill", title: group.name)
    }

    private func toggleMuteAll() {
        let members = store.allMembers
        guard !members.isEmpty else { return }
        let mute = !store.isMuted(members)
        store.setMuted(mute, members: members)
        hud.show(symbol: mute ? "speaker.slash.fill" : Self.volumeSymbol(for: store.averageVolume), level: mute ? 0 : store.averageVolume)
    }

    static func volumeSymbol(for level: Int) -> String {
        switch level {
        case 0: "speaker.slash.fill"
        case 1..<34: "speaker.wave.1.fill"
        case 34..<67: "speaker.wave.2.fill"
        default: "speaker.wave.3.fill"
        }
    }
}
