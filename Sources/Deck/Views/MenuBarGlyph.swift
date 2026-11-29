import AppKit

enum MenuBarGlyph {
    private static let size = NSSize(width: 18, height: 16)
    private static let columns: [CGFloat] = [4, 9, 14]
    private static let idleKnobs: [CGFloat] = [5, 10.5, 7]
    private static let playingKnobs: [CGFloat] = [10, 5, 8.5]

    static let idle = make(knobs: idleKnobs, filled: false)
    static let playing = make(knobs: playingKnobs, filled: true)

    private static func make(knobs: [CGFloat], filled: Bool) -> NSImage {
        let image = NSImage(size: size, flipped: false) { _ in
            NSColor.black.set()
            let knobRadius: CGFloat = 2.4
            let gap: CGFloat = 1.1
            for (x, knobY) in zip(columns, knobs) {
                let track = NSBezierPath()
                track.lineWidth = 1.5
                track.lineCapStyle = .round
                track.move(to: NSPoint(x: x, y: 1.5))
                track.line(to: NSPoint(x: x, y: knobY - knobRadius - gap))
                track.move(to: NSPoint(x: x, y: knobY + knobRadius + gap))
                track.line(to: NSPoint(x: x, y: size.height - 1.5))
                track.stroke()

                let knobRect = NSRect(x: x - knobRadius, y: knobY - knobRadius, width: knobRadius * 2, height: knobRadius * 2)
                if filled {
                    NSBezierPath(ovalIn: knobRect).fill()
                } else {
                    let knob = NSBezierPath(ovalIn: knobRect.insetBy(dx: 0.65, dy: 0.65))
                    knob.lineWidth = 1.3
                    knob.stroke()
                }
            }
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = "Deck"
        return image
    }
}
