import SwiftUI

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
