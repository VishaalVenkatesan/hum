import SwiftUI

enum ToolsTab: String, CaseIterable, Identifiable {
    case quick
    case stats
    case clip
    case timer
    case dev

    var id: String { rawValue }

    var title: String {
        switch self {
        case .quick: "Quick"
        case .stats: "Stats"
        case .clip: "Clipboard"
        case .timer: "Timer"
        case .dev: "Dev"
        }
    }
}

struct ToolsPage: View {
    @AppStorage(Preferences.lastToolsTab) private var tab = ToolsTab.quick

    var body: some View {
        VStack(spacing: 0) {
            SegmentedPicker(options: ToolsTab.allCases, selection: $tab, title: \.title)
                .padding(12)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    switch tab {
                    case .quick:
                        AwakeSection()
                        QuickActionsSection()
                        WindowPlacementSection()
                        SystemSection()
                    case .stats:
                        StatsSection()
                        NetworkSection()
                    case .clip:
                        ClipboardSection()
                    case .timer:
                        TimerSection()
                    case .dev:
                        PortsSection()
                        RestartSection()
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            }
            .scrollIndicators(.never)
            .frame(maxHeight: .infinity)
        }
    }
}

private struct QuickActionsSection: View {
    @Environment(AppController.self) private var app

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Quick actions")
            VStack(spacing: 0) {
                ToolRow(title: "Pick color", detail: app.lastPickedColor.map { "Last: \($0) · copied" } ?? "Eyedropper, copies hex", shortcut: "⌃⌥C", action: app.pickColor)
                CardDivider()
                ToolRow(title: "Swap main display", detail: "Laptop ⇄ monitor", shortcut: "⌃⌥D", action: app.toggleMainDisplay)
                CardDivider()
                ToolRow(title: "Clear notifications", detail: "Dismiss every banner", shortcut: "⌃⌥N", action: app.clearNotifications)
                CardDivider()
                ToolRow(title: "Clean keyboard", detail: "Lock keys while you wipe it", shortcut: nil, action: app.cleanKeyboard)
                CardDivider()
                ToolRow(title: "Eject all disks", detail: "External drives and images", shortcut: nil, action: app.ejectAll)
                CardDivider()
                ToolRow(title: app.micMutedFrom == nil ? "Mute microphone" : "Unmute microphone", detail: app.micMutedFrom == nil ? "Input volume to zero" : "Muted · restores your level", shortcut: "⌃⌥K", action: app.toggleMic)
                CardDivider()
                ToolRow(title: "Lock screen", detail: "Sleep display now", shortcut: "⌃⌥L") { Task { await QuickCommands.lockScreen() } }
            }
            .card()
        }
    }
}

private struct SystemSection: View {
    @Environment(SystemToggles.self) private var system

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "System")
            VStack(spacing: 0) {
                toggle("Dark mode", isOn: system.isDarkMode) { await system.setDarkMode($0) }
                CardDivider()
                toggle("Hide desktop icons", isOn: system.desktopIconsHidden) { await system.setDesktopIconsHidden($0) }
                CardDivider()
                toggle("Show hidden files", isOn: system.hiddenFilesShown) { await system.setHiddenFilesShown($0) }
            }
            .card()
            FootnoteText(text: "Desktop icons and hidden files restart Finder.")
        }
    }

    private func toggle(_ title: String, isOn: Bool, set: @escaping @MainActor (Bool) async -> Void) -> some View {
        Toggle(title, isOn: Binding(get: { isOn }, set: { value in Task { await set(value) } }))
            .toggleStyle(DeckToggleStyle())
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
    }
}

struct ToolRow: View {
    let title: String
    let detail: String
    let shortcut: String?
    let action: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Theme.text(13))
                Text(detail)
                    .font(Theme.text(11))
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(1)
            }
            Spacer()
            if let shortcut {
                Text(shortcut)
                    .font(Theme.text(12))
                    .foregroundStyle(Theme.tertiary)
            }
            Button("Run", action: action)
                .buttonStyle(DeckButtonStyle())
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }
}
