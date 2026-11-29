import SwiftUI

struct ClipboardSection: View {
    @Environment(AppController.self) private var app
    @Environment(ClipboardHistory.self) private var clipboard

    var body: some View {
        @Bindable var clipboard = clipboard
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Clipboard history", trailing: clipboard.items.isEmpty ? nil : "\(clipboard.items.count)")
            Toggle("Record history", isOn: $clipboard.isEnabled)
                .toggleStyle(DeckToggleStyle())
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .card()
            VStack(spacing: 0) {
                if clipboard.items.isEmpty {
                    EmptyRowText(text: clipboard.isEnabled ? "Copy some text and it lands here." : "History is off.")
                } else {
                    ForEach(clipboard.items) { item in
                        ClipRow(item: item, onCopy: { clipboard.copy(item) }, onRemove: { clipboard.remove(item) })
                        if item.id != clipboard.items.last?.id {
                            CardDivider()
                        }
                    }
                }
            }
            .card()
            HStack(spacing: 8) {
                Button("Make plain text", action: app.makeClipboardPlain)
                    .buttonStyle(DeckButtonStyle(kind: .primary))
                Spacer()
                Button("Clear", action: clipboard.clear)
                    .buttonStyle(DeckButtonStyle(kind: .danger))
                    .disabled(clipboard.items.isEmpty)
            }
            FootnoteText(text: "Kept in memory only, gone when Deck quits. Password managers' copies are skipped.")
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
                        .font(Theme.text(12))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(item.copiedAt, style: .relative)
                        .font(Theme.text(11))
                        .foregroundStyle(Theme.tertiary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Copy again")
            RemoveButton(isVisible: isHovering, action: onRemove)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(isHovering ? Theme.hover : .clear)
        .onHover { isHovering = $0 }
    }
}
