import CoreGraphics

enum DisplayArranger {
    enum Outcome {
        case laptopMain
        case externalMain
        case singleDisplay
        case failed
    }

    static func toggleMainDisplay() -> Outcome {
        let displays = onlineDisplays()
        guard let builtIn = displays.first(where: { CGDisplayIsBuiltin($0) != 0 }),
              displays.contains(where: { CGDisplayIsBuiltin($0) == 0 }) else { return .singleDisplay }

        let mirrored = displays.contains { CGDisplayIsInMirrorSet($0) != 0 }
        let laptopIsMain = CGDisplayIsMain(builtIn) != 0 && !mirrored
        let target = laptopIsMain ? displays.first { $0 != builtIn } ?? builtIn : builtIn

        var config: CGDisplayConfigRef?
        guard CGBeginDisplayConfiguration(&config) == .success, let config else { return .failed }

        for display in displays where CGDisplayIsInMirrorSet(display) != 0 {
            CGConfigureDisplayMirrorOfDisplay(config, display, kCGNullDirectDisplay)
        }
        for (display, origin) in origins(for: displays, main: target, mirrored: mirrored) {
            CGConfigureDisplayOrigin(config, display, Int32(origin.x), Int32(origin.y))
        }

        guard CGCompleteDisplayConfiguration(config, .permanently) == .success else {
            CGCancelDisplayConfiguration(config)
            return .failed
        }
        return target == builtIn ? .laptopMain : .externalMain
    }

    private static func onlineDisplays() -> [CGDirectDisplayID] {
        var ids = [CGDirectDisplayID](repeating: 0, count: 16)
        var count: UInt32 = 0
        guard CGGetOnlineDisplayList(UInt32(ids.count), &ids, &count) == .success else { return [] }
        return Array(ids.prefix(Int(count)))
    }

    private static func origins(for displays: [CGDirectDisplayID], main: CGDirectDisplayID, mirrored: Bool) -> [(CGDirectDisplayID, CGPoint)] {
        guard mirrored else {
            let offset = CGDisplayBounds(main).origin
            return displays.map { display in
                let origin = CGDisplayBounds(display).origin
                return (display, CGPoint(x: origin.x - offset.x, y: origin.y - offset.y))
            }
        }

        var cursor = CGDisplayBounds(main).width
        return [(main, .zero)] + displays.filter { $0 != main }.map { display in
            defer { cursor += CGDisplayBounds(display).width }
            return (display, CGPoint(x: cursor, y: 0))
        }
    }
}
