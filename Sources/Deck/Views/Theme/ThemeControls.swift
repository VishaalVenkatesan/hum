import SwiftUI

struct DeckButtonStyle: ButtonStyle {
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
            .font(Theme.text(12, .medium))
            .lineLimit(1)
            .padding(.horizontal, 10)
            .frame(minHeight: 26)
            .foregroundStyle(foreground)
            .background(background(pressed: pressed), in: Capsule())
            .glass(in: Capsule(), tint: kind == .primary ? Theme.accent : nil)
            .opacity(isEnabled ? 1 : 0.4)
            .contentShape(Rectangle())
            .animation(.easeOut(duration: 0.1), value: pressed)
    }

    private var foreground: Color {
        switch kind {
        case .plain: Theme.ink
        case .primary: .white
        case .danger: Theme.danger
        }
    }

    private func background(pressed: Bool) -> Color {
        switch kind {
        case .plain: pressed ? Theme.control : .clear
        case .primary: pressed ? Color.black.opacity(0.15) : .clear
        case .danger: Theme.danger.opacity(pressed ? 0.24 : 0.14)
        }
    }
}

struct DeckToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            configuration.isOn.toggle()
        } label: {
            HStack(spacing: 10) {
                configuration.label
                    .font(Theme.text(13))
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: 8)
                SwitchKnob(isOn: configuration.isOn)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private struct SwitchKnob: View {
    let isOn: Bool

    var body: some View {
        Capsule()
            .fill(isOn ? Theme.accent : Theme.track)
            .frame(width: 32, height: 19)
            .overlay(alignment: isOn ? .trailing : .leading) {
                Circle()
                    .fill(.white)
                    .shadow(color: .black.opacity(0.25), radius: 1, y: 0.5)
                    .padding(2)
            }
            .animation(.spring(duration: 0.22, bounce: 0.2), value: isOn)
    }
}

struct SegmentedPicker<Value: Hashable>: View {
    let options: [Value]
    @Binding var selection: Value
    let title: (Value) -> String

    @Namespace private var namespace

    var body: some View {
        HStack(spacing: 2) {
            ForEach(options, id: \.self) { option in
                let selected = option == selection
                Button {
                    selection = option
                } label: {
                    Text(title(option))
                        .font(Theme.text(12, selected ? .semibold : .regular))
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, minHeight: 24)
                        .foregroundStyle(selected ? Theme.ink : Theme.secondary)
                        .background {
                            if selected {
                                Color.clear
                                    .glass(in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                                    .matchedGeometryEffect(id: "selection", in: namespace)
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(2)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(Theme.line, lineWidth: 1))
        .animation(.spring(duration: 0.25, bounce: 0.1), value: selection)
    }
}

struct SectionHeader: View {
    let title: String
    var trailing: String?

    var body: some View {
        HStack(spacing: 6) {
            Text(title)
                .font(Theme.text(12, .semibold))
                .foregroundStyle(Theme.secondary)
            Spacer()
            if let trailing {
                Text(trailing)
                    .font(Theme.numeric(11))
                    .foregroundStyle(Theme.tertiary)
            }
        }
        .padding(.horizontal, 4)
    }
}

struct FootnoteText: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Theme.text(11))
            .foregroundStyle(Theme.tertiary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 4)
    }
}

struct EmptyRowText: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Theme.text(12))
            .foregroundStyle(Theme.secondary)
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct RemoveButton: View {
    let isVisible: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(Theme.secondary)
                .frame(width: 20, height: 20)
                .background(Theme.control, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .opacity(isVisible ? 1 : 0)
    }
}

struct BackHeader: View {
    let title: String
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: 6) {
            Button(action: onBack) {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.accent)
                    Text(title)
                        .font(Theme.text(14, .semibold))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(PressableStyle())
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }
}
