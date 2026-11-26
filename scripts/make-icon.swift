import AppKit

let canvas: CGFloat = 1024
let tile = CGRect(x: 100, y: 100, width: 824, height: 824)
let radius: CGFloat = 184

let background = NSColor(red: 0.04, green: 0.04, blue: 0.04, alpha: 1)
let ink = NSColor(red: 0.95, green: 0.95, blue: 0.93, alpha: 1)
let accent = NSColor(red: 0.83, green: 1, blue: 0, alpha: 1)
let line = NSColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1)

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
    background.setFill()
    shape.fill()

    NSGraphicsContext.saveGraphicsState()
    shape.addClip()

    line.setFill()
    for index in 1..<8 {
        NSRect(x: tile.minX, y: tile.minY + CGFloat(index) * 103, width: tile.width, height: 3).fill()
    }

    let baseline: CGFloat = 330
    let barWidth: CGFloat = 92
    let gap: CGFloat = 34
    let heights: [CGFloat] = [200, 380, 290, 440, 240]
    let totalWidth = CGFloat(heights.count) * barWidth + CGFloat(heights.count - 1) * gap
    var x = (canvas - totalWidth) / 2
    for (index, height) in heights.enumerated() {
        let bar = NSRect(x: x, y: baseline, width: barWidth, height: height)
        NSColor(red: 0.22, green: 0.22, blue: 0.22, alpha: 1).setFill()
        bar.offsetBy(dx: 16, dy: -16).fill()
        (index == 3 ? ink : accent).setFill()
        bar.fill()
        x += barWidth + gap
    }

    ink.setFill()
    NSRect(x: tile.minX, y: 280, width: tile.width, height: 16).fill()

    let font = NSFont.monospacedSystemFont(ofSize: 132, weight: .black)
    let attributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: ink, .kern: 18]
    let label = NSAttributedString(string: "HUM", attributes: attributes)
    let labelSize = label.size()
    label.draw(at: NSPoint(x: (canvas - labelSize.width) / 2 + 9, y: 132))

    accent.setFill()
    NSRect(x: 752, y: 776, width: 48, height: 48).fill()

    NSGraphicsContext.restoreGraphicsState()

    ink.setStroke()
    let border = NSBezierPath(roundedRect: tile.insetBy(dx: 10, dy: 10), xRadius: radius - 10, yRadius: radius - 10)
    border.lineWidth = 20
    border.stroke()
}

let output = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
for base in [16, 32, 128, 256, 512] {
    try render(size: base).write(to: output.appending(path: "icon_\(base)x\(base).png"))
    try render(size: base * 2).write(to: output.appending(path: "icon_\(base)x\(base)@2x.png"))
}
