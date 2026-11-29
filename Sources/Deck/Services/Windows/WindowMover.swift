import ApplicationServices

enum WindowMover {
    static func isStandardWindow(_ window: AXUIElement) -> Bool {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(window, kAXSubroleAttribute as CFString, &value) == .success else { return false }
        return (value as? String) == kAXStandardWindowSubrole as String
    }

    static func move(_ window: AXUIElement, into target: CGRect) {
        guard let frame = frame(of: window) else { return }
        let center = CGPoint(x: frame.midX, y: frame.midY)
        guard !target.contains(center) else { return }

        let source = ScreenGeometry.visibleFrame(containing: center) ?? frame
        let size = CGSize(width: min(frame.width, target.width), height: min(frame.height, target.height))
        let origin = CGPoint(
            x: target.minX + fraction(frame.minX - source.minX, free: source.width - frame.width) * (target.width - size.width),
            y: target.minY + fraction(frame.minY - source.minY, free: source.height - frame.height) * (target.height - size.height)
        )

        set(origin, on: window)
        if size != frame.size {
            set(size, on: window)
            set(origin, on: window)
        }
    }

    private static func fraction(_ offset: CGFloat, free: CGFloat) -> CGFloat {
        guard free > 0 else { return 0.5 }
        return min(max(offset / free, 0), 1)
    }

    static func setFrame(_ rect: CGRect, on window: AXUIElement) {
        set(rect.origin, on: window)
        set(rect.size, on: window)
        set(rect.origin, on: window)
    }

    static func frame(of window: AXUIElement) -> CGRect? {
        var origin = CGPoint.zero
        var size = CGSize.zero
        guard let positionValue = attribute(kAXPositionAttribute, of: window),
              let sizeValue = attribute(kAXSizeAttribute, of: window),
              AXValueGetValue(positionValue, .cgPoint, &origin),
              AXValueGetValue(sizeValue, .cgSize, &size) else { return nil }
        return CGRect(origin: origin, size: size)
    }

    private static func attribute(_ name: String, of window: AXUIElement) -> AXValue? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(window, name as CFString, &value) == .success,
              let value, CFGetTypeID(value) == AXValueGetTypeID() else { return nil }
        return (value as! AXValue)
    }

    private static func set(_ point: CGPoint, on window: AXUIElement) {
        var point = point
        guard let value = AXValueCreate(.cgPoint, &point) else { return }
        AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, value)
    }

    private static func set(_ size: CGSize, on window: AXUIElement) {
        var size = size
        guard let value = AXValueCreate(.cgSize, &size) else { return }
        AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, value)
    }
}
