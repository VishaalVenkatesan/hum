import AppKit
import ApplicationServices
import Carbon.HIToolbox

enum SnapLayout: CaseIterable, Identifiable {
    case left
    case right
    case maximize
    case center

    var id: Self { self }

    var title: String {
        switch self {
        case .left: "Left half"
        case .right: "Right half"
        case .maximize: "Fill screen"
        case .center: "Center"
        }
    }

    var keyCode: Int {
        switch self {
        case .left: kVK_LeftArrow
        case .right: kVK_RightArrow
        case .maximize: kVK_UpArrow
        case .center: kVK_DownArrow
        }
    }

    func frame(in screen: CGRect) -> CGRect {
        switch self {
        case .left: CGRect(x: screen.minX, y: screen.minY, width: screen.width / 2, height: screen.height)
        case .right: CGRect(x: screen.midX, y: screen.minY, width: screen.width / 2, height: screen.height)
        case .maximize: screen
        case .center: screen.insetBy(dx: screen.width * 0.15, dy: screen.height * 0.1)
        }
    }
}

@MainActor
enum WindowSnapper {
    enum Outcome {
        case snapped
        case needsPermission
        case noWindow
    }

    static func snap(_ layout: SnapLayout) -> Outcome {
        guard Accessibility.isTrusted else { return .needsPermission }
        guard let app = NSWorkspace.shared.menuBarOwningApplication ?? NSWorkspace.shared.frontmostApplication,
              app.processIdentifier != ProcessInfo.processInfo.processIdentifier else { return .noWindow }
        let element = AXUIElementCreateApplication(app.processIdentifier)
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, kAXFocusedWindowAttribute as CFString, &value) == .success,
              let value, CFGetTypeID(value) == AXUIElementGetTypeID() else { return .noWindow }
        let window = value as! AXUIElement
        guard let frame = WindowMover.frame(of: window),
              let screen = ScreenGeometry.visibleFrame(containing: CGPoint(x: frame.midX, y: frame.midY)) else { return .noWindow }
        WindowMover.setFrame(layout.frame(in: screen), on: window)
        return .snapped
    }
}
