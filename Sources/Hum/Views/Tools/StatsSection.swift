import SwiftUI

struct StatsSection: View {
    @Environment(SystemStats.self) private var stats

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            BrutalHeader(title: "Live", trailing: "EVERY 2S")
            VStack(spacing: 0) {
                MeterRow(title: "CPU", value: String(format: "%.0f%%", stats.cpuPercent), fraction: stats.cpuPercent / 100)
                ToolDivider()
                MeterRow(
                    title: "Memory",
                    value: "\(Self.bytes(Int64(stats.memoryUsed))) / \(Self.bytes(Int64(stats.memoryTotal)))",
                    fraction: Double(stats.memoryUsed) / Double(max(stats.memoryTotal, 1))
                )
                ToolDivider()
                MeterRow(
                    title: "Disk",
                    value: "\(Self.bytes(stats.diskFree)) free",
                    fraction: 1 - Double(stats.diskFree) / Double(max(stats.diskTotal, 1))
                )
                if let battery = stats.battery {
                    ToolDivider()
                    MeterRow(title: "Battery", value: batteryText(battery), fraction: Double(battery.percent) / 100)
                }
                ToolDivider()
                HStack {
                    Text("UPTIME").font(Brutal.label(11))
                    Spacer()
                    Text(Self.uptime(stats.uptime)).font(Brutal.mono(11)).foregroundStyle(Brutal.dim)
                }
                .padding(10)
            }
            .brutalBox()
        }
        .task {
            while !Task.isCancelled {
                stats.refresh()
                try? await Task.sleep(for: .seconds(2))
            }
        }
    }

    private func batteryText(_ battery: BatteryInfo) -> String {
        var parts = ["\(battery.percent)%", battery.isCharging ? "charging" : battery.onAC ? "plugged in" : "on battery"]
        if let health = battery.healthPercent { parts.append("health \(health)%") }
        if let cycles = battery.cycles { parts.append("\(cycles) cycles") }
        return parts.joined(separator: " · ")
    }

    private static func bytes(_ value: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: value, countStyle: .memory)
    }

    private static func uptime(_ seconds: TimeInterval) -> String {
        let total = Int(seconds)
        let days = total / 86_400, hours = total % 86_400 / 3600, minutes = total % 3600 / 60
        return days > 0 ? "\(days)d \(hours)h \(minutes)m" : "\(hours)h \(minutes)m"
    }
}

private struct MeterRow: View {
    let title: String
    let value: String
    let fraction: Double

    private var clamped: Double { min(max(fraction, 0), 1) }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title.uppercased()).font(Brutal.label(11))
                Spacer()
                Text(value).font(Brutal.mono(11)).foregroundStyle(Brutal.dim).lineLimit(1)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Rectangle().fill(Brutal.line)
                    Rectangle()
                        .fill(clamped > 0.85 ? Brutal.alert : Brutal.accent)
                        .frame(width: proxy.size.width * clamped)
                }
            }
            .frame(height: 6)
            .animation(.easeOut(duration: 0.3), value: clamped)
        }
        .padding(10)
    }
}

struct NetworkSection: View {
    @Environment(NetworkInfo.self) private var network

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            BrutalHeader(title: "Network")
            VStack(spacing: 0) {
                ForEach(network.localAddresses, id: \.interface) { entry in
                    AddressRow(label: entry.interface, address: entry.address)
                    ToolDivider()
                }
                HStack(spacing: 10) {
                    Text("PUBLIC").font(Brutal.label(11)).frame(width: 64, alignment: .leading)
                    if let address = network.publicAddress {
                        Text(address).font(Brutal.mono(12, .semibold)).textSelection(.enabled)
                        Spacer()
                        CopyButton(text: address)
                    } else {
                        Spacer()
                        Button(network.isFetchingPublic ? "…" : "Look up") { Task { await network.fetchPublic() } }
                            .buttonStyle(BrutalButtonStyle(kind: .primary))
                            .disabled(network.isFetchingPublic)
                    }
                }
                .padding(10)
            }
            .brutalBox()
            BrutalNote(text: "Public IP is looked up only when you ask, via api.ipify.org.")
        }
        .task { network.refreshLocal() }
    }
}

private struct AddressRow: View {
    let label: String
    let address: String

    var body: some View {
        HStack(spacing: 10) {
            Text(label.uppercased()).font(Brutal.label(11)).frame(width: 64, alignment: .leading)
            Text(address).font(Brutal.mono(12, .semibold)).textSelection(.enabled)
            Spacer()
            CopyButton(text: address)
        }
        .padding(10)
    }
}

struct CopyButton: View {
    let text: String
    @State private var copied = false

    var body: some View {
        Button(copied ? "Copied" : "Copy") {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(text, forType: .string)
            copied = true
            Task {
                try? await Task.sleep(for: .seconds(1.2))
                copied = false
            }
        }
        .buttonStyle(BrutalButtonStyle())
    }
}
