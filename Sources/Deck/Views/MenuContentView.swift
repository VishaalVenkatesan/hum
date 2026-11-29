import SwiftUI

enum AppTab: String, CaseIterable, Identifiable {
    case sonos
    case claude
    case tools
    case agenda
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .sonos: "Sonos"
        case .claude: "Claude"
        case .tools: "Tools"
        case .agenda: "Agenda"
        case .settings: "Settings"
        }
    }

    var symbol: String {
        switch self {
        case .sonos: "hifispeaker.fill"
        case .claude: "sparkle"
        case .tools: "wrench.and.screwdriver.fill"
        case .agenda: "checklist"
        case .settings: "gearshape.fill"
        }
    }
}

struct MenuContentView: View {
    @AppStorage(Preferences.lastTab) private var tab = AppTab.sonos

    var body: some View {
        VStack(spacing: 0) {
            TabRail(selection: $tab)
            Rectangle().fill(Theme.line).frame(height: 1)
            Group {
                switch tab {
                case .sonos: SonosPage()
                case .claude: ClaudePage()
                case .tools: ToolsPage()
                case .agenda: AgendaPage()
                case .settings: SettingsPage()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .frame(width: 360, height: 600)
        .background(Theme.background)
        .foregroundStyle(Theme.ink)
        .font(Theme.text(13))
        .environment(\.colorScheme, .dark)
        .preferredColorScheme(.dark)
    }
}

private struct TabRail: View {
    @Binding var selection: AppTab

    var body: some View {
        HStack(spacing: 4) {
            ForEach(AppTab.allCases) { tab in
                TabButton(tab: tab, isSelected: tab == selection) { selection = tab }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
    }
}

private struct TabButton: View {
    let tab: AppTab
    let isSelected: Bool
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: tab.symbol)
                    .font(.system(size: 14, weight: .medium))
                    .frame(height: 17)
                Text(tab.title)
                    .font(Theme.text(10.5, isSelected ? .semibold : .medium))
            }
            .foregroundStyle(isSelected ? Theme.accent : Theme.secondary)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(
                isSelected ? Theme.control : isHovering ? Theme.hover : .clear,
                in: RoundedRectangle(cornerRadius: 8, style: .continuous)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
    }
}
