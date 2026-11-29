import SwiftUI

enum ToolTab: String, CaseIterable, Identifiable {
    case actions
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
        case .actions: "Actions"
        case .windows: "Windows"
        case .sound: "Sound"
        case .storage: "Storage"
        case .clipboard: "Clipboard"
        case .timer: "Timer"
        case .activity: "Activity"
        case .network: "Network"
        case .ports: "Ports"
        case .system: "System"
        }
    }

    static let firstRow: [ToolTab] = [.actions, .windows, .sound, .storage, .clipboard]
    static let secondRow: [ToolTab] = [.timer, .activity, .network, .ports, .system]
}

struct ToolTabContent: View {
    let tab: ToolTab

    var body: some View {
        switch tab {
        case .actions:
            ActionGrid()
            AwakeSection()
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
            DeckSection()
        }
    }
}
