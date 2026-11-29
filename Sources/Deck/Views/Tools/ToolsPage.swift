import SwiftUI

struct ToolsPage: View {
    @AppStorage(Preferences.lastToolsTab) private var tab = ToolTab.actions

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 6) {
                SegmentedPicker(options: ToolTab.firstRow, selection: $tab, title: \.title)
                SegmentedPicker(options: ToolTab.secondRow, selection: $tab, title: \.title)
            }
            .padding(12)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ToolTabContent(tab: tab)
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            }
            .scrollIndicators(.never)
            .id(tab)
        }
    }
}
