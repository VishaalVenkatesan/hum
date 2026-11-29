import SwiftUI

struct StorageSection: View {
    @Environment(StorageCleaner.self) private var storage

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Safe to clear", trailing: storage.freeBytes.map { "\(Self.bytes($0)) free" })
            VStack(spacing: 0) {
                ForEach(storage.targets) { target in
                    StorageRow(
                        target: target,
                        size: storage.sizes[target.id],
                        isCleaning: storage.cleaning.contains(target.id)
                    ) { Task { await storage.clean(target) } }
                    if target.id != storage.targets.last?.id {
                        CardDivider()
                    }
                }
            }
            .card()
            HStack {
                FootnoteText(text: storage.isScanning ? "Measuring…" : "\(Self.bytes(storage.reclaimable)) can be cleared.")
                Spacer(minLength: 8)
                Button("Rescan") { Task { await storage.scan() } }
                    .buttonStyle(DeckButtonStyle())
                    .disabled(storage.isScanning)
            }
        }
        .task { await storage.scan() }
    }

    static func bytes(_ value: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: value, countStyle: .file)
    }
}

private struct StorageRow: View {
    let target: StorageTarget
    let size: Int64?
    let isCleaning: Bool
    let onClean: () -> Void

    @State private var isConfirming = false

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(target.title)
                    .font(Theme.text(13))
                Text(target.detail)
                    .font(Theme.text(11))
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            Text(size.map { $0 == 0 ? "Empty" : StorageSection.bytes($0) } ?? "–")
                .font(Theme.numeric(12))
                .foregroundStyle(Theme.secondary)
            if isCleaning {
                ProgressView()
                    .controlSize(.small)
                    .frame(width: 60)
            } else if isConfirming {
                Button("Confirm") {
                    isConfirming = false
                    onClean()
                }
                .buttonStyle(DeckButtonStyle(kind: .danger))
            } else {
                Button("Clear") { isConfirming = true }
                    .buttonStyle(DeckButtonStyle())
                    .disabled((size ?? 0) == 0)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .onHover { hovering in
            if !hovering { isConfirming = false }
        }
    }
}
