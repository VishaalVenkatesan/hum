import AppKit

let canvas: CGFloat = 1024
let tile = CGRect(x: 100, y: 100, width: 824, height: 824)
let radius: CGFloat = 184

let top = NSColor(red: 0.2, green: 0.2, blue: 0.22, alpha: 1)
let bottom = NSColor(red: 0.09, green: 0.09, blue: 0.1, alpha: 1)
let track = NSColor(white: 1, alpha: 0.14)
let ink = NSColor(red: 0.96, green: 0.96, blue: 0.97, alpha: 1)
let accent = NSColor(red: 0.04, green: 0.52, blue: 1, alpha: 1)

func render(size: Int) -> Data {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
    )!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let scale = CGFloat(size) / canvas
    NSGraphicsContext.current!.cgContext.scaleBy(x: scale, y: scale)
    draw()
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

func draw() {
    let shape = NSBezierPath(roundedRect: tile, xRadius: radius, yRadius: radius)
    NSGradient(starting: top, ending: bottom)!.draw(in: shape, angle: -90)

    NSColor(white: 1, alpha: 0.08).setStroke()
    let rim = NSBezierPath(roundedRect: tile.insetBy(dx: 2, dy: 2), xRadius: radius - 2, yRadius: radius - 2)
    rim.lineWidth = 4
    rim.stroke()

    let columns: [CGFloat] = [342, 512, 682]
    let knobs: [CGFloat] = [600, 420, 660]
    let trackWidth: CGFloat = 44
    let trackBottom: CGFloat = 270
    let trackTop: CGFloat = 754
    for (index, x) in columns.enumerated() {
        let trackRect = NSRect(x: x - trackWidth / 2, y: trackBottom, width: trackWidth, height: trackTop - trackBottom)
        track.setFill()
        NSBezierPath(roundedRect: trackRect, xRadius: trackWidth / 2, yRadius: trackWidth / 2).fill()

        let fillColor = index == 1 ? accent : ink
        let filled = NSRect(x: trackRect.minX, y: trackBottom, width: trackWidth, height: knobs[index] - trackBottom)
        fillColor.withAlphaComponent(index == 1 ? 1 : 0.9).setFill()
        NSBezierPath(roundedRect: filled, xRadius: trackWidth / 2, yRadius: trackWidth / 2).fill()

        let knobSize: CGFloat = 104
        let knob = NSRect(x: x - knobSize / 2, y: knobs[index] - knobSize / 2, width: knobSize, height: knobSize)
        NSGraphicsContext.saveGraphicsState()
        let shadow = NSShadow()
        shadow.shadowColor = NSColor(white: 0, alpha: 0.45)
        shadow.shadowBlurRadius = 18
        shadow.shadowOffset = NSSize(width: 0, height: -6)
        shadow.set()
        ink.setFill()
        NSBezierPath(ovalIn: knob).fill()
        NSGraphicsContext.restoreGraphicsState()
    }
}

let output = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
for base in [16, 32, 128, 256, 512] {
    try render(size: base).write(to: output.appending(path: "icon_\(base)x\(base).png"))
    try render(size: base * 2).write(to: output.appending(path: "icon_\(base)x\(base)@2x.png"))
}
