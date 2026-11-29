import SwiftUI

struct ToolsPage: View {
    @State private var panel: ToolPanel?

    var body: some View {
        if let panel {
            ToolPanelView(panel: panel) { self.panel = nil }
        } else {
            ToolsHome { panel = $0 }
        }
    }
}

private struct ToolsHome: View {
    let onOpen: (ToolPanel) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                ActionGrid()
                AwakeSection()
                PanelList(onOpen: onOpen)
            }
            .padding(12)
        }
        .scrollIndicators(.never)
    }
}

private struct PanelList: View {
    @Environment(AudioDevices.self) private var audio
    @Environment(StorageCleaner.self) private var storage
    @Environment(ClipboardHistory.self) private var clipboard
    @Environment(FocusTimer.self) private var timer
    let onOpen: (ToolPanel) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "More")
            VStack(spacing: 0) {
                ForEach(ToolPanel.allCases) { panel in
                    PanelRow(title: panel.title, status: status(for: panel)) { onOpen(panel) }
                    if panel != ToolPanel.allCases.last {
                        CardDivider()
                    }
                }
            }
            .card()
        }
        .onAppear {
            audio.refresh()
            storage.refreshFreeSpace()
        }
    }

    private func status(for panel: ToolPanel) -> PanelStatus {
        switch panel {
        case .windows: .text("⌃⌥⌘ arrows")
        case .sound: audio.currentOutputName.map(PanelStatus.text) ?? .none
        case .storage: storage.freeBytes.map { .text("\(Self.bytes($0)) free") } ?? .none
        case .clipboard: .text(clipboard.isEnabled ? "\(clipboard.items.count)" : "Off")
        case .timer: timer.endsAt.map(PanelStatus.countdown) ?? .none
        case .activity, .network, .ports, .system: .none
        }
    }

    private static func bytes(_ value: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: value, countStyle: .file)
    }
}

private enum PanelStatus {
    case none
    case text(String)
    case countdown(Date)
}

private struct PanelRow: View {
    let title: String
    let status: PanelStatus
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(title)
                    .font(Theme.text(13))
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: 8)
                statusView
                    .font(Theme.numeric(12))
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(1)
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Theme.tertiary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(isHovering ? Theme.hover : .clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
    }

    @ViewBuilder
    private var statusView: some View {
        switch status {
        case .none: EmptyView()
        case .text(let text): Text(text)
        case .countdown(let endsAt): Text(timerInterval: Date()...max(endsAt, Date()), countsDown: true)
        }
    }
}
