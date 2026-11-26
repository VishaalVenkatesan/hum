import SwiftUI

struct PortsSection: View {
    @Environment(PortScanner.self) private var scanner

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            BrutalHeader(title: "Listening ports", trailing: scanner.ports.isEmpty ? nil : "\(scanner.ports.count)")
            VStack(spacing: 0) {
                if scanner.ports.isEmpty {
                    Text(scanner.isScanning ? "Scanning…" : "Nothing of yours is listening.")
                        .font(Brutal.mono(11))
                        .foregroundStyle(Brutal.dim)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    ForEach(scanner.ports) { port in
                        PortRow(port: port) { Task { await scanner.kill(port) } }
                        if port.id != scanner.ports.last?.id {
                            ToolDivider()
                        }
                    }
                }
            }
            .brutalBox()
            HStack {
                BrutalNote(text: "Dev servers and anything else you started. Kill sends a normal quit signal.")
                Spacer(minLength: 8)
                Button("Rescan") { Task { await scanner.scan() } }
                    .buttonStyle(BrutalButtonStyle())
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
                .font(Brutal.label(13))
                .foregroundStyle(Brutal.accent)
                .frame(width: 64, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(port.command)
                    .font(Brutal.mono(12, .semibold))
                    .lineLimit(1)
                Text("pid \(port.pid)")
                    .font(Brutal.mono(10))
                    .foregroundStyle(Brutal.dim)
            }
            Spacer()
            if let url = URL(string: "http://localhost:\(port.port)") {
                Button("Open") { NSWorkspace.shared.open(url) }
                    .buttonStyle(BrutalButtonStyle())
            }
            Button("Kill", action: onKill)
                .buttonStyle(BrutalButtonStyle(kind: .danger))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
    }
}
