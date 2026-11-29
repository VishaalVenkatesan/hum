import SwiftUI

enum Theme {
    static let background = Color(red: 0.11, green: 0.11, blue: 0.118)
    static let surface = Color.white.opacity(0.045)
    static let control = Color.white.opacity(0.08)
    static let controlPressed = Color.white.opacity(0.14)
    static let hover = Color.white.opacity(0.05)
    static let line = Color.white.opacity(0.08)
    static let track = Color.white.opacity(0.12)
    static let ink = Color(red: 0.96, green: 0.96, blue: 0.97)
    static let secondary = Color(red: 0.6, green: 0.6, blue: 0.62)
    static let tertiary = Color(red: 0.42, green: 0.42, blue: 0.44)
    static let accent = Color(red: 0.04, green: 0.52, blue: 1)
    static let success = Color(red: 0.19, green: 0.82, blue: 0.35)
    static let warning = Color(red: 1, green: 0.62, blue: 0.04)
    static let danger = Color(red: 1, green: 0.27, blue: 0.23)

    static let cardRadius: CGFloat = 10
    static let controlRadius: CGFloat = 7

    static func text(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight)
    }

    static func numeric(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight).monospacedDigit()
    }
}

struct CardModifier: ViewModifier {
    var fill: Color = Theme.surface
    var radius: CGFloat = Theme.cardRadius

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        content
            .background(fill, in: shape)
            .overlay(shape.strokeBorder(Theme.line, lineWidth: 1))
            .clipShape(shape)
    }
}

extension View {
    func card(fill: Color = Theme.surface, radius: CGFloat = Theme.cardRadius) -> some View {
        modifier(CardModifier(fill: fill, radius: radius))
    }
}

struct CardDivider: View {
    var inset: CGFloat = 12

    var body: some View {
        Rectangle()
            .fill(Theme.line)
            .frame(height: 1)
            .padding(.leading, inset)
    }
}

extension View {
    @ViewBuilder
    func glass(in shape: some Shape, tint: Color? = nil, interactive: Bool = false) -> some View {
        if #available(macOS 26, *) {
            glassEffect(Glass.regular.tint(tint).interactive(interactive), in: shape)
        } else {
            background(tint.map { AnyShapeStyle($0.opacity(0.6)) } ?? AnyShapeStyle(.ultraThinMaterial), in: shape)
        }
    }
}
