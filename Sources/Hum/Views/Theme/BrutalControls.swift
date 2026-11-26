import SwiftUI

struct BrutalButtonStyle: ButtonStyle {
    enum Kind {
        case plain
        case primary
        case danger
    }

    var kind: Kind = .plain
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        configuration.label
            .font(Brutal.label(11))
            .textCase(.uppercase)
            .padding(.horizontal, 10)
            .frame(minHeight: 28)
            .foregroundStyle(pressed ? Brutal.background : foreground)
            .background(pressed ? fill : background)
            .overlay(Rectangle().strokeBorder(fill, lineWidth: Brutal.border))
            .opacity(isEnabled ? 1 : 0.35)
            .contentShape(Rectangle())
    }

    private var fill: Color {
        switch kind {
        case .plain: Brutal.ink
        case .primary: Brutal.accent
        case .danger: Brutal.alert
        }
    }

    private var background: Color { kind == .primary ? Brutal.accent : .clear }
    private var foreground: Color { kind == .primary ? Brutal.background : fill }
}

struct BrutalToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            configuration.isOn.toggle()
        } label: {
            HStack(spacing: 10) {
                configuration.label
                    .font(Brutal.mono(12))
                    .foregroundStyle(Brutal.ink)
                Spacer(minLength: 8)
                Text(configuration.isOn ? "ON" : "OFF")
                    .font(Brutal.label(10))
                    .frame(width: 38, height: 20)
                    .foregroundStyle(configuration.isOn ? Brutal.background : Brutal.dim)
                    .background(configuration.isOn ? Brutal.accent : .clear)
                    .overlay(Rectangle().strokeBorder(configuration.isOn ? Brutal.accent : Brutal.line, lineWidth: Brutal.border))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct BrutalSegmented<Value: Hashable>: View {
    let options: [Value]
    @Binding var selection: Value
    let title: (Value) -> String

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(options.enumerated()), id: \.element) { index, option in
                let selected = option == selection
                Button {
                    selection = option
                } label: {
                    Text(title(option))
                        .font(Brutal.label(11))
                        .textCase(.uppercase)
                        .frame(maxWidth: .infinity, minHeight: 30)
                        .foregroundStyle(selected ? Brutal.background : Brutal.dim)
                        .background(selected ? Brutal.accent : .clear)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                if index < options.count - 1 {
                    Rectangle().fill(Brutal.line).frame(width: Brutal.border)
                }
            }
        }
        .overlay(Rectangle().strokeBorder(Brutal.line, lineWidth: Brutal.border))
    }
}

struct BrutalHeader: View {
    let title: String
    var trailing: String?

    var body: some View {
        HStack(spacing: 6) {
            Rectangle().fill(Brutal.accent).frame(width: 6, height: 6)
            Text(title)
                .font(Brutal.label(10))
                .textCase(.uppercase)
                .foregroundStyle(Brutal.dim)
                .tracking(1.2)
            Spacer()
            if let trailing {
                Text(trailing)
                    .font(Brutal.label(10))
                    .foregroundStyle(Brutal.dim)
            }
        }
    }
}

struct BrutalNote: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Brutal.mono(10))
            .foregroundStyle(Brutal.dim)
            .fixedSize(horizontal: false, vertical: true)
    }
}
