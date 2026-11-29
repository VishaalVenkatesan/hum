import SwiftUI

struct PortsSection: View {
    @Environment(PortScanner.self) private var scanner

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Listening ports", trailing: scanner.ports.isEmpty ? nil : "\(scanner.ports.count)")
            VStack(spacing: 0) {
                if scanner.ports.isEmpty {
                    EmptyRowText(text: scanner.isScanning ? "Scanning…" : "Nothing of yours is listening.")
                } else {
                    ForEach(scanner.ports) { port in
                        PortRow(port: port) { Task { await scanner.kill(port) } }
                        if port.id != scanner.ports.last?.id {
                            CardDivider()
                        }
                    }
                }
            }
            .card()
            HStack {
                FootnoteText(text: "Dev servers and anything else you started. Kill sends a normal quit signal.")
                Spacer(minLength: 8)
                Button("Rescan") { Task { await scanner.scan() } }
                    .buttonStyle(DeckButtonStyle())
                    .disabled(scanner.isScanning)
            }
        }
        .task { await scanner.scan() }
    }
}

private struct PortRow: View {
    let port: ListeningPort
    let onKill: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Text(":\(port.port)")
                .font(Theme.numeric(14, .semibold))
                .foregroundStyle(Theme.accent)
                .frame(width: 64, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(port.command)
                    .font(Theme.text(13, .medium))
                    .lineLimit(1)
                Text("pid \(port.pid)")
                    .font(Theme.numeric(11))
                    .foregroundStyle(Theme.tertiary)
            }
            Spacer()
            if let url = URL(string: "http://localhost:\(port.port)") {
                Button("Open") { NSWorkspace.shared.open(url) }
                    .buttonStyle(DeckButtonStyle())
            }
            Button("Kill", action: onKill)
                .buttonStyle(DeckButtonStyle(kind: .danger))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }
}
