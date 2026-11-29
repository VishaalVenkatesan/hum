import SwiftUI

struct AgendaRow: View {
    @Environment(AgendaStore.self) private var agenda
    let item: AgendaItem

    @State private var isHovering = false

    private var isBuilding: Bool { item.status == .building }
    private var isBusy: Bool { agenda.busy.contains(item.id) }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(item.text)
                .font(Theme.text(13))
                .lineLimit(3)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 6) {
                if let repo = item.repo, !repo.isEmpty {
                    tag(repo, color: Theme.secondary)
                }
                if isBuilding {
                    tag("Building", color: Theme.accent)
                }
                Spacer(minLength: 4)
                if !isBuilding {
                    Button("Build") { Task { await agenda.build(item) } }
                        .buttonStyle(DeckButtonStyle(kind: .primary))
                }
                Button("Done") { Task { await agenda.markDone(item) } }
                    .buttonStyle(DeckButtonStyle())
                RemoveButton(isVisible: isHovering) { Task { await agenda.drop(item) } }
                    .help("Remove")
            }
            .disabled(isBusy)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(isHovering ? Theme.hover : .clear)
        .onHover { isHovering = $0 }
    }

    private func tag(_ title: String, color: Color) -> some View {
        Text(title)
            .font(Theme.text(11, .medium))
            .lineLimit(1)
            .padding(.horizontal, 7)
            .frame(height: 20)
            .foregroundStyle(color)
            .background(color.opacity(0.14), in: Capsule())
    }
}
