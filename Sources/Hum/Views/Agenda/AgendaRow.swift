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
                .font(Brutal.mono(12))
                .lineLimit(3)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 6) {
                if let repo = item.repo, !repo.isEmpty {
                    tag(repo, foreground: Brutal.ink, fill: .clear, stroke: Brutal.line)
                }
                if isBuilding {
                    tag("Building", foreground: Brutal.background, fill: Brutal.accent, stroke: Brutal.accent)
                }
                Spacer(minLength: 4)
                if !isBuilding {
                    Button("Build") { Task { await agenda.build(item) } }
                        .buttonStyle(BrutalButtonStyle(kind: .primary))
                }
                Button("Done") { Task { await agenda.markDone(item) } }
                    .buttonStyle(BrutalButtonStyle())
                Button { Task { await agenda.drop(item) } } label: {
                    Image(systemName: "xmark").font(.system(size: 9, weight: .bold)).frame(width: 18, height: 18)
                }
                .buttonStyle(PressableStyle())
                .opacity(isHovering ? 1 : 0.35)
                .help("Remove")
            }
            .disabled(isBusy)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(isHovering ? Brutal.line.opacity(0.5) : .clear)
        .onHover { isHovering = $0 }
    }

    private func tag(_ title: String, foreground: Color, fill: Color, stroke: Color) -> some View {
        Text(title.uppercased())
            .font(Brutal.label(9))
            .lineLimit(1)
            .padding(.horizontal, 6)
            .frame(height: 18)
            .foregroundStyle(foreground)
            .background(fill)
            .overlay(Rectangle().strokeBorder(stroke, lineWidth: Brutal.hairline))
    }
}
