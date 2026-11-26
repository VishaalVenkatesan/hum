import AppKit
import ApplicationServices
import Observation

@MainActor
@Observable
final class WindowPlacer {
    var target: WindowTarget = WindowTarget(rawValue: UserDefaults.standard.string(forKey: Preferences.windowTarget) ?? "") ?? .anywhere {
        didSet {
            UserDefaults.standard.set(target.rawValue, forKey: Preferences.windowTarget)
            refresh()
        }
    }

    private(set) var isTrusted = Accessibility.isTrusted

    @ObservationIgnored private var observers: [pid_t: AXObserver] = [:]
    @ObservationIgnored private var workspaceTokens: [NSObjectProtocol] = []
    @ObservationIgnored private var trustPoller: Task<Void, Never>?

    private static let settleDelay = Duration.milliseconds(150)
    private static let launchDelay = Duration.milliseconds(400)
    private static let attachRetries = 5

    func start() {
        refresh()
    }

    func requestAccess() {
        Accessibility.requestAccess()
        refresh()
    }

    func refresh() {
        isTrusted = Accessibility.isTrusted
        guard target != .anywhere else {
            stopTrustPolling()
            detachAll()
            return
        }
        guard isTrusted else {
            detachAll()
            startTrustPolling()
            return
        }
        stopTrustPolling()
        watchWorkspace()
        NSWorkspace.shared.runningApplications.forEach { attach($0, attempt: 0) }
    }

    fileprivate func windowCreated(_ window: AXUIElement) {
        Task { [weak self] in
            try? await Task.sleep(for: Self.settleDelay)
            self?.place(window)
        }
    }

    private func place(_ window: AXUIElement) {
        guard target != .anywhere, ScreenGeometry.hasMultipleDisplays,
              WindowMover.isStandardWindow(window),
              let frame = ScreenGeometry.visibleFrame(for: target) else { return }
        WindowMover.move(window, into: frame)
    }

    private func launched(_ app: NSRunningApplication) {
        attach(app, attempt: 0)
        Task { [weak self] in
            try? await Task.sleep(for: Self.launchDelay)
            self?.placeWindows(of: app)
        }
    }

    private func placeWindows(of app: NSRunningApplication) {
        var value: CFTypeRef?
        let element = AXUIElementCreateApplication(app.processIdentifier)
        guard AXUIElementCopyAttributeValue(element, kAXWindowsAttribute as CFString, &value) == .success,
              let windows = value as? [AXUIElement] else { return }
        windows.forEach(place)
    }

    private func attach(_ app: NSRunningApplication, attempt: Int) {
        let pid = app.processIdentifier
        guard target != .anywhere, isTrusted, observers[pid] == nil, !app.isTerminated,
              app.activationPolicy == .regular, pid != ProcessInfo.processInfo.processIdentifier else { return }

        var created: AXObserver?
        guard AXObserverCreate(pid, windowCreatedCallback, &created) == .success, let observer = created else { return }
        let refcon = Unmanaged.passUnretained(self).toOpaque()
        let status = AXObserverAddNotification(observer, AXUIElementCreateApplication(pid), kAXWindowCreatedNotification as CFString, refcon)
        guard status == .success || status == .notificationAlreadyRegistered else {
            guard attempt < Self.attachRetries else { return }
            Task { [weak self] in
                try? await Task.sleep(for: .milliseconds(500))
                self?.attach(app, attempt: attempt + 1)
            }
            return
        }
        CFRunLoopAddSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(observer), .defaultMode)
        observers[pid] = observer
    }

    private func detach(_ pid: pid_t) {
        guard let observer = observers.removeValue(forKey: pid) else { return }
        CFRunLoopRemoveSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(observer), .defaultMode)
    }

    private func detachAll() {
        observers.keys.forEach(detach)
        workspaceTokens.forEach(NSWorkspace.shared.notificationCenter.removeObserver)
        workspaceTokens = []
    }

    private func watchWorkspace() {
        guard workspaceTokens.isEmpty else { return }
        let center = NSWorkspace.shared.notificationCenter
        workspaceTokens = [
            center.addObserver(forName: NSWorkspace.didLaunchApplicationNotification, object: nil, queue: .main) { [weak self] note in
                guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication else { return }
                MainActor.assumeIsolated { self?.launched(app) }
            },
            center.addObserver(forName: NSWorkspace.didTerminateApplicationNotification, object: nil, queue: .main) { [weak self] note in
                guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication else { return }
                MainActor.assumeIsolated { self?.detach(app.processIdentifier) }
            }
        ]
    }

    private func startTrustPolling() {
        guard trustPoller == nil else { return }
        trustPoller = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(2))
                guard Accessibility.isTrusted else { continue }
                self?.trustPoller = nil
                self?.refresh()
                return
            }
        }
    }

    private func stopTrustPolling() {
        trustPoller?.cancel()
        trustPoller = nil
    }
}

private let windowCreatedCallback: AXObserverCallback = { _, element, _, refcon in
    guard let refcon else { return }
    let placer = Unmanaged<WindowPlacer>.fromOpaque(refcon).takeUnretainedValue()
    MainActor.assumeIsolated { placer.windowCreated(element) }
}
