import SwiftUI

struct WindowsSection: View {
    @Environment(AppController.self) private var app
    @Environment(\.dismiss) private var dismiss

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 2)

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Snap the front window")
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(SnapLayout.allCases) { layout in
                    ActionTile(title: layout.title, detail: shortcut(for: layout)) {
                        dismiss()
                        app.snap(layout)
                    }
                }
            }
            FootnoteText(text: "Works from anywhere with the shortcuts. Needs Accessibility access.")
        }
    }

    private func shortcut(for layout: SnapLayout) -> String {
        HotKey(keyCode: layout.keyCode, label: layout.title, modifiers: HotKey.windowModifiers) {}.shortcutLabel
    }
}
