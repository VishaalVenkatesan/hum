import AppKit

enum ScreenGeometry {
    static var hasMultipleDisplays: Bool { NSScreen.screens.count > 1 }

    static func visibleFrame(for target: WindowTarget) -> CGRect? {
        let screens = NSScreen.screens
        let screen: NSScreen?
        switch target {
        case .laptop: screen = screens.first { isBuiltIn($0) }
        case .monitor: screen = screens.first { !isBuiltIn($0) }
        case .anywhere: screen = nil
        }
        return screen.map { axRect(from: $0.visibleFrame) }
    }

    static func visibleFrame(containing point: CGPoint) -> CGRect? {
        NSScreen.screens.map { axRect(from: $0.visibleFrame) }.first { $0.contains(point) }
            ?? NSScreen.screens.first { axRect(from: $0.frame).contains(point) }.map { axRect(from: $0.visibleFrame) }
    }

    private static func isBuiltIn(_ screen: NSScreen) -> Bool {
        guard let number = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber else { return false }
        return CGDisplayIsBuiltin(CGDirectDisplayID(number.uint32Value)) != 0
    }

    private static func axRect(from rect: CGRect) -> CGRect {
        let primaryHeight = NSScreen.screens.first?.frame.height ?? 0
        return CGRect(x: rect.minX, y: primaryHeight - rect.maxY, width: rect.width, height: rect.height)
    }
}
