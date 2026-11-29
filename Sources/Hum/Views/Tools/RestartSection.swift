import SwiftUI

struct RestartSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Unstick macOS")
            VStack(spacing: 0) {
                ToolRow(title: "Restart Dock", detail: "Frozen Dock, Mission Control, Spaces", shortcut: nil) { restart("Dock") }
                CardDivider()
                ToolRow(title: "Restart Finder", detail: "Stuck windows or desktop", shortcut: nil) { restart("Finder") }
                CardDivider()
                ToolRow(title: "Restart menu bar", detail: "Missing or frozen menu bar icons", shortcut: nil) { restart("SystemUIServer") }
                CardDivider()
                ToolRow(title: "Restart Control Center", detail: "Wi-Fi, sound, Bluetooth menus", shortcut: nil) { restart("ControlCenter") }
            }
            .card()
            FootnoteText(text: "macOS relaunches each one instantly.")
        }
    }

    private func restart(_ process: String) {
        Task { await QuickCommands.restart(process) }
    }
}
