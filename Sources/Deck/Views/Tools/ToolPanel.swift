import SwiftUI

enum ToolPanel: CaseIterable, Identifiable {
    case windows
    case sound
    case storage
    case clipboard
    case timer
    case activity
    case network
    case ports
    case system

    var id: Self { self }

    var title: String {
        switch self {
        case .windows: "Windows"
        case .sound: "Sound devices"
        case .storage: "Storage"
        case .clipboard: "Clipboard history"
        case .timer: "Timer"
        case .activity: "Activity"
        case .network: "Network"
        case .ports: "Listening ports"
        case .system: "System"
        }
    }
}

struct ToolPanelView: View {
    let panel: ToolPanel
    let onBack: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            BackHeader(title: panel.title, onBack: onBack)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    content
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            }
            .scrollIndicators(.never)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch panel {
        case .windows:
            WindowsSection()
            WindowPlacementSection()
        case .sound:
            AudioSection()
        case .storage:
            StorageSection()
        case .clipboard:
            ClipboardSection()
        case .timer:
            TimerSection()
        case .activity:
            StatsSection()
        case .network:
            NetworkSection()
        case .ports:
            PortsSection()
        case .system:
            SystemSection()
            RestartSection()
        }
    }
}
