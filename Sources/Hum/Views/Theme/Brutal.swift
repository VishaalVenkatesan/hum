import SwiftUI

enum Brutal {
    static let background = Color(red: 0.04, green: 0.04, blue: 0.04)
    static let surface = Color(red: 0.08, green: 0.08, blue: 0.08)
    static let ink = Color(red: 0.95, green: 0.95, blue: 0.93)
    static let dim = Color(red: 0.54, green: 0.54, blue: 0.52)
    static let line = Color(red: 0.2, green: 0.2, blue: 0.2)
    static let accent = Color(red: 0.83, green: 1, blue: 0)
    static let alert = Color(red: 1, green: 0.23, blue: 0)

    static let border: CGFloat = 2
    static let hairline: CGFloat = 1

    static func mono(_ size: CGFloat, _ weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }

    static func label(_ size: CGFloat = 10) -> Font {
        .system(size: size, weight: .bold, design: .monospaced)
    }
}

struct BrutalBox: ViewModifier {
    var fill: Color = Brutal.surface
    var stroke: Color = Brutal.line
    var width: CGFloat = Brutal.border

    func body(content: Content) -> some View {
        content
            .background(fill)
            .overlay(Rectangle().strokeBorder(stroke, lineWidth: width))
    }
}

extension View {
    func brutalBox(fill: Color = Brutal.surface, stroke: Color = Brutal.line, width: CGFloat = Brutal.border) -> some View {
        modifier(BrutalBox(fill: fill, stroke: stroke, width: width))
    }
}
