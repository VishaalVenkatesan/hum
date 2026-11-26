import SwiftUI

struct LevelSlider: View {
    let title: String
    let level: Int
    let muted: Bool
    var height: CGFloat = 34
    let onChange: (Int) -> Void
    let onToggleMute: () -> Void

    @State private var isDragging = false
    @State private var startedOnIcon = false
    @State private var isHovering = false

    private var fraction: CGFloat { muted ? 0 : CGFloat(level) / 100 }
    private var icon: String { muted ? "speaker.slash.fill" : AppController.volumeSymbol(for: level) }
    private var iconZone: CGFloat { height + 6 }

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let fillWidth = width * fraction

            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(isHovering ? Brutal.line : Brutal.surface)
                Rectangle()
                    .fill(muted ? Brutal.dim : Brutal.accent)
                    .frame(width: fillWidth)
                label(color: Brutal.ink)
                label(color: Brutal.background)
                    .mask(alignment: .leading) {
                        Rectangle().frame(width: fillWidth)
                    }
            }
            .overlay(Rectangle().strokeBorder(Brutal.line, lineWidth: Brutal.border))
            .contentShape(Rectangle())
            .gesture(drag(width: width))
            .onHover { isHovering = $0 }
        }
        .frame(height: height)
        .animation(.easeOut(duration: 0.12), value: fraction)
        .accessibilityElement()
        .accessibilityLabel(title)
        .accessibilityValue(muted ? "Muted" : "\(level) percent")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: onChange(min(level + 5, 100))
            case .decrement: onChange(max(level - 5, 0))
            @unknown default: break
            }
        }
    }

    private func label(color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .frame(width: 18)
                .contentTransition(.symbolEffect(.replace))
            Text(title)
                .textCase(.uppercase)
                .lineLimit(1)
            Spacer(minLength: 4)
            Text(muted ? "MUTE" : String(format: "%03d", level))

        }
        .font(Brutal.label(height > 30 ? 11 : 10))
        .padding(.horizontal, 12)
        .foregroundStyle(color)
    }

    private func drag(width: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                if !isDragging {
                    isDragging = true
                    startedOnIcon = value.startLocation.x < iconZone
                }
                if startedOnIcon && abs(value.translation.width) < 3 { return }
                startedOnIcon = false
                let ratio = min(max(value.location.x / max(width, 1), 0), 1)
                onChange(Int((ratio * 100).rounded()))
            }
            .onEnded { value in
                if startedOnIcon && abs(value.translation.width) < 3 {
                    onToggleMute()
                }
                isDragging = false
                startedOnIcon = false
            }
    }
}
