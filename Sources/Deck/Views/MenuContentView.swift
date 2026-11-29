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
        .background(Theme.background.opacity(0.55))
        .foregroundStyle(Theme.ink)
        .focusEffectDisabled()
        .font(Theme.text(13))
        .environment(\.colorScheme, .dark)
        .preferredColorScheme(.dark)
    }
}

private struct TabRail: View {
    @Binding var selection: AppTab

    @Namespace private var namespace

    var body: some View {
        HStack(spacing: 2) {
            ForEach(AppTab.allCases) { tab in
                TabButton(tab: tab, isSelected: tab == selection, namespace: namespace) { selection = tab }
            }
        }
        .padding(3)
        .background(Theme.surface, in: Capsule())
        .overlay(Capsule().strokeBorder(Theme.line, lineWidth: 1))
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .animation(.spring(duration: 0.3, bounce: 0.12), value: selection)
    }
}

private struct TabButton: View {
    let tab: AppTab
    let isSelected: Bool
    let namespace: Namespace.ID
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Text(tab.title)
                .font(Theme.text(12, isSelected ? .semibold : .medium))
                .foregroundStyle(isSelected ? Theme.ink : isHovering ? Theme.ink.opacity(0.8) : Theme.secondary)
                .frame(maxWidth: .infinity, minHeight: 26)
                .background {
                    if isSelected {
                        Color.clear
                            .glass(in: Capsule())
                            .matchedGeometryEffect(id: "tab", in: namespace)
                    }
                }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
    }
}
