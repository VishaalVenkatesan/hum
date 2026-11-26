import SwiftUI

struct AgendaPage: View {
    @Environment(AgendaStore.self) private var agenda

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                AgendaComposer()
                VStack(alignment: .leading, spacing: 8) {
                    BrutalHeader(title: "Build later", trailing: agenda.items.isEmpty ? nil : "\(agenda.items.count)")
                    VStack(spacing: 0) {
                        if agenda.items.isEmpty {
                            Text("Nothing saved for later.")
                                .font(Brutal.mono(11))
                                .foregroundStyle(Brutal.dim)
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        } else {
                            ForEach(agenda.items) { item in
                                AgendaRow(item: item)
                                if item.id != agenda.items.last?.id {
                                    ToolDivider()
                                }
                            }
                        }
                    }
                    .brutalBox()
                    BrutalNote(text: "Shared with Lester. Build starts a session for it now.")
                }
            }
            .padding(12)
        }
        .scrollIndicators(.never)
        .frame(maxHeight: 620)
        .fixedSize(horizontal: false, vertical: true)
        .onAppear(perform: agenda.reload)
    }
}

private struct AgendaComposer: View {
    @Environment(AgendaStore.self) private var agenda
    @State private var text = ""

    private var canAdd: Bool {
        !agenda.isAdding && !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            BrutalHeader(title: "Save for later")
            HStack(spacing: 8) {
                TextField("", text: $text, prompt: Text("Something to build…").foregroundStyle(Brutal.dim))
                    .textFieldStyle(.plain)
                    .font(Brutal.mono(12))
                    .padding(.horizontal, 10)
                    .frame(minHeight: 30)
                    .brutalBox()
                    .onSubmit(submit)
                Button("Add", action: submit)
                    .buttonStyle(BrutalButtonStyle(kind: .primary))
                    .disabled(!canAdd)
            }
        }
    }

    private func submit() {
        guard canAdd else { return }
        let entry = text
        Task {
            if await agenda.add(entry) {
                text = ""
            }
        }
    }
}
