import SwiftUI

struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(configuration.isPressed ? Brutal.accent : Brutal.ink)
            .contentShape(Rectangle())
    }
}
