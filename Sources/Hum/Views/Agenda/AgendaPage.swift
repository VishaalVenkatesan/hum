import SwiftUI

struct AgendaPage: View {
    @Environment(AgendaStore.self) private var agenda

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                AgendaComposer()
                VStack(alignment: .leading, spacing: 8) {
                    SectionHeader(title: "Build later", trailing: agenda.items.isEmpty ? nil : "\(agenda.items.count)")
                    VStack(spacing: 0) {
                        if agenda.items.isEmpty {
                            EmptyRowText(text: "Nothing saved for later.")
                        } else {
                            ForEach(agenda.items) { item in
                                AgendaRow(item: item)
                                if item.id != agenda.items.last?.id {
                                    CardDivider()
                                }
                            }
                        }
                    }
                    .card()
                    FootnoteText(text: "Shared with Lester. Build starts a session for it now.")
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
            SectionHeader(title: "Save for later")
            HStack(spacing: 8) {
                TextField("", text: $text, prompt: Text("Something to build…").foregroundStyle(Theme.tertiary))
                    .textFieldStyle(.plain)
                    .font(Theme.text(13))
                    .padding(.horizontal, 10)
                    .frame(minHeight: 26)
                    .card(radius: Theme.controlRadius)
                    .onSubmit(submit)
                Button("Add", action: submit)
                    .buttonStyle(HumButtonStyle(kind: .primary))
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
