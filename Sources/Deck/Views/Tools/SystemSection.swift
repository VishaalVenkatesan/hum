import SwiftUI

struct SystemSection: View {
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
