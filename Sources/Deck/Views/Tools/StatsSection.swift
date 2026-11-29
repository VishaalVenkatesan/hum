import SwiftUI

struct StatsSection: View {
    @Environment(SystemStats.self) private var stats

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Live", trailing: "Every 2s")
            VStack(spacing: 0) {
                MeterRow(title: "CPU", value: String(format: "%.0f%%", stats.cpuPercent), fraction: stats.cpuPercent / 100)
                CardDivider()
                MeterRow(
                    title: "Memory",
                    value: "\(Self.bytes(Int64(stats.memoryUsed))) / \(Self.bytes(Int64(stats.memoryTotal)))",
                    fraction: Double(stats.memoryUsed) / Double(max(stats.memoryTotal, 1))
                )
                CardDivider()
                MeterRow(
                    title: "Disk",
                    value: "\(Self.bytes(stats.diskFree)) free",
                    fraction: 1 - Double(stats.diskFree) / Double(max(stats.diskTotal, 1))
                )
                if let battery = stats.battery {
                    CardDivider()
                    MeterRow(title: "Battery", value: batteryText(battery), fraction: Double(battery.percent) / 100)
                }
                CardDivider()
                HStack {
                    Text("Uptime").font(Theme.text(13))
                    Spacer()
                    Text(Self.uptime(stats.uptime)).font(Theme.numeric(12)).foregroundStyle(Theme.secondary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
            }
            .card()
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
                Text(title).font(Theme.text(13))
                Spacer()
                Text(value).font(Theme.numeric(12)).foregroundStyle(Theme.secondary).lineLimit(1)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.track)
                    Capsule()
                        .fill(clamped > 0.85 ? Theme.danger : Theme.accent)
                        .frame(width: proxy.size.width * clamped)
                }
            }
            .frame(height: 5)
            .animation(.easeOut(duration: 0.3), value: clamped)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }
}

struct NetworkSection: View {
    @Environment(NetworkInfo.self) private var network

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Network")
            VStack(spacing: 0) {
                ForEach(network.localAddresses, id: \.interface) { entry in
                    AddressRow(label: entry.interface, address: entry.address)
                    CardDivider()
                }
                HStack(spacing: 10) {
                    Text("Public").font(Theme.text(13)).foregroundStyle(Theme.secondary).frame(width: 64, alignment: .leading)
                    if let address = network.publicAddress {
                        Text(address).font(Theme.numeric(13, .medium)).textSelection(.enabled)
                        Spacer()
                        CopyButton(text: address)
                    } else {
                        Spacer()
                        Button(network.isFetchingPublic ? "…" : "Look up") { Task { await network.fetchPublic() } }
                            .buttonStyle(DeckButtonStyle(kind: .primary))
                            .disabled(network.isFetchingPublic)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }
            .card()
            FootnoteText(text: "Public IP is looked up only when you ask, via api.ipify.org.")
        }
        .task { network.refreshLocal() }
    }
}

private struct AddressRow: View {
    let label: String
    let address: String

    var body: some View {
        HStack(spacing: 10) {
            Text(label).font(Theme.text(13)).foregroundStyle(Theme.secondary).frame(width: 64, alignment: .leading)
            Text(address).font(Theme.numeric(13, .medium)).textSelection(.enabled)
            Spacer()
            CopyButton(text: address)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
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
        .buttonStyle(DeckButtonStyle())
    }
}
