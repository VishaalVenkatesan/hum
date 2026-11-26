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
        case .settings: "Set"
        }
    }
}

struct MenuContentView: View {
    @AppStorage(Preferences.lastTab) private var tab = AppTab.sonos

    var body: some View {
        VStack(spacing: 0) {
            TabRail(selection: $tab)
            Rectangle().fill(Brutal.line).frame(height: Brutal.border)
            Group {
                switch tab {
                case .sonos: SonosPage()
                case .claude: ClaudePage()
                case .tools: ToolsPage()
                case .agenda: AgendaPage()
                case .settings: SettingsPage()
                }
            }
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .frame(width: 360)
        .background(Brutal.background)
        .foregroundStyle(Brutal.ink)
        .environment(\.colorScheme, .dark)
        .preferredColorScheme(.dark)
    }
}

private struct TabRail: View {
    @Binding var selection: AppTab

    var body: some View {
        HStack(spacing: 0) {
            Text("HUM")
                .font(Brutal.label(13))
                .tracking(2)
                .foregroundStyle(Brutal.background)
                .frame(width: 56, height: 36)
                .background(Brutal.ink)
            ForEach(AppTab.allCases) { tab in
                let selected = tab == selection
                Button {
                    selection = tab
                } label: {
                    Text(tab.title)
                        .font(Brutal.label(11))
                        .textCase(.uppercase)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .foregroundStyle(selected ? Brutal.background : Brutal.dim)
                        .background(selected ? Brutal.accent : .clear)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }
}
