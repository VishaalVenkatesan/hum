import AppKit
import SwiftUI

@MainActor
final class KeyboardCleanController {
    private var windows: [NSWindow] = []
    private var safetyTask: Task<Void, Never>?

    static let safetyLimit: TimeInterval = 300

    var isActive: Bool { !windows.isEmpty }

    func start() -> KeyboardLock.StartResult {
        guard !isActive else { return .locked }
        let result = KeyboardLock.lock()
        guard result == .locked else { return result }
        windows = NSScreen.screens.map(makeWindow)
        windows.forEach { $0.orderFrontRegardless() }
        windows.first?.makeKey()
        NSApp.activate(ignoringOtherApps: true)
        safetyTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(Self.safetyLimit))
            guard !Task.isCancelled else { return }
            self?.stop()
        }
        return .locked
    }

    func stop() {
        safetyTask?.cancel()
        safetyTask = nil
        KeyboardLock.unlock()
        windows.forEach { $0.orderOut(nil) }
        windows.removeAll()
    }

    private func makeWindow(for screen: NSScreen) -> NSWindow {
        let window = OverlayWindow(contentRect: screen.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        window.level = .screenSaver
        window.isOpaque = false
        window.backgroundColor = .clear
        window.isReleasedWhenClosed = false
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        window.contentView = NSHostingView(rootView: KeyboardCleanView(endsAt: .now + Self.safetyLimit) { [weak self] in self?.stop() })
        window.setFrame(screen.frame, display: true)
        return window
    }
}

private final class OverlayWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}
