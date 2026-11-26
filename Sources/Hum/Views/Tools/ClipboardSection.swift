import SwiftUI

struct ClipboardSection: View {
    @Environment(AppController.self) private var app
    @Environment(ClipboardHistory.self) private var clipboard

    var body: some View {
        @Bindable var clipboard = clipboard
        VStack(alignment: .leading, spacing: 8) {
            BrutalHeader(title: "Clipboard history", trailing: clipboard.items.isEmpty ? nil : "\(clipboard.items.count)")
            Toggle("Record history", isOn: $clipboard.isEnabled)
                .toggleStyle(BrutalToggleStyle())
                .padding(10)
                .brutalBox()
            VStack(spacing: 0) {
                if clipboard.items.isEmpty {
                    Text(clipboard.isEnabled ? "Copy some text and it lands here." : "History is off.")
                        .font(Brutal.mono(11))
                        .foregroundStyle(Brutal.dim)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    ForEach(clipboard.items) { item in
                        ClipRow(item: item, onCopy: { clipboard.copy(item) }, onRemove: { clipboard.remove(item) })
                        if item.id != clipboard.items.last?.id {
                            ToolDivider()
                        }
                    }
                }
            }
            .brutalBox()
            HStack(spacing: 8) {
                Button("Make plain text", action: app.makeClipboardPlain)
                    .buttonStyle(BrutalButtonStyle(kind: .primary))
                Spacer()
                Button("Clear", action: clipboard.clear)
                    .buttonStyle(BrutalButtonStyle(kind: .danger))
                    .disabled(clipboard.items.isEmpty)
            }
            BrutalNote(text: "Kept in memory only, gone when Hum quits. Password managers' copies are skipped.")
        }
    }
}

private struct ClipRow: View {
    let item: ClipItem
    let onCopy: () -> Void
    let onRemove: () -> Void

    @State private var isHovering = false

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Button(action: onCopy) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.text.trimmingCharacters(in: .whitespacesAndNewlines))
                        .font(Brutal.mono(11))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(item.copiedAt, style: .relative)
                        .font(Brutal.mono(9))
                        .foregroundStyle(Brutal.dim)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Copy again")
            Button(action: onRemove) {
                Image(systemName: "xmark").font(.system(size: 9, weight: .bold)).frame(width: 18, height: 18)
            }
            .buttonStyle(PressableStyle())
            .opacity(isHovering ? 1 : 0.35)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(isHovering ? Brutal.line.opacity(0.5) : .clear)
        .onHover { isHovering = $0 }
    }
}
