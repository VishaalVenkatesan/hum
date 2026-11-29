import CoreGraphics
import Foundation
import OSLog

enum KeyboardLock {
    enum StartResult {
        case locked
        case needsAccessibility
        case needsInputMonitoring
        case failed
    }

    private nonisolated(unsafe) static var tap: CFMachPort?
    private nonisolated(unsafe) static var source: CFRunLoopSource?

    private static let systemDefinedEventType: UInt32 = 14

    private static var mask: CGEventMask {
        let types: [UInt32] = [
            CGEventType.keyDown.rawValue,
            CGEventType.keyUp.rawValue,
            CGEventType.flagsChanged.rawValue,
            systemDefinedEventType
        ]
        return types.reduce(CGEventMask(0)) { $0 | (CGEventMask(1) << $1) }
    }

    private static let log = Logger(subsystem: "com.vishaalvenkatesan.deck", category: "keyboard-lock")

    static var isLocked: Bool { tap != nil }

    static func lock() -> StartResult {
        guard tap == nil else { return .locked }
        let trusted = Accessibility.isTrusted
        let listen = CGPreflightListenEventAccess()
        log.notice("lock requested: accessibility=\(trusted, privacy: .public) listen=\(listen, privacy: .public)")
        guard trusted else { return .needsAccessibility }
        guard listen else {
            CGRequestListenEventAccess()
            return .needsInputMonitoring
        }
        guard let port = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: { _, type, event, _ in
                if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                    if let tap = KeyboardLock.tap { CGEvent.tapEnable(tap: tap, enable: true) }
                    return Unmanaged.passUnretained(event)
                }
                return nil
            },
            userInfo: nil
        ) else {
            log.error("event tap creation failed")
            return .failed
        }
        let runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, port, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: port, enable: true)
        tap = port
        source = runLoopSource
        return .locked
    }

    static func unlock() {
        guard let port = tap else { return }
        CGEvent.tapEnable(tap: port, enable: false)
        if let source {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
        }
        CFMachPortInvalidate(port)
        tap = nil
        source = nil
    }
}
