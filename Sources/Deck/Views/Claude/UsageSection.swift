import SwiftUI

struct UsageSection: View {
    @Environment(ClaudeUsageStore.self) private var usage

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                SectionHeader(title: "Usage", trailing: updatedText)
                Button {
                    Task { await usage.refresh() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Theme.secondary)
                        .rotationEffect(.degrees(usage.isLoading ? 360 : 0))
                        .animation(usage.isLoading ? .linear(duration: 0.9).repeatForever(autoreverses: false) : .default, value: usage.isLoading)
                        .frame(width: 22, height: 22)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressableStyle())
                .disabled(usage.isLoading)
                .help("Check usage again")
            }
            if usage.accounts.isEmpty {
                EmptyRowText(text: usage.error ?? (usage.isLoading ? "Asking Lester…" : "No usage yet."))
                    .card()
            } else {
                ForEach(usage.accounts) { account in
                    AccountCard(account: account)
                }
                if let error = usage.error {
                    FootnoteText(text: error)
                }
            }
        }
        .task { await usage.refreshIfStale() }
    }

    private var updatedText: String? {
        usage.updatedAt.map { "Updated \($0.formatted(date: .omitted, time: .shortened))" }
    }
}

private struct AccountCard: View {
    let account: ClaudeAccountUsage

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("Account \(account.account)")
                    .font(Theme.text(13, .semibold))
                if let plan = account.plan {
                    Text(plan.capitalized)
                        .font(Theme.text(11, .medium))
                        .foregroundStyle(Theme.secondary)
                }
                Spacer()
                if account.running {
                    Text("Lester uses this one")
                        .font(Theme.text(11))
                        .foregroundStyle(Theme.accent)
                }
            }
            switch account.status {
            case .notLoggedIn:
                notice("Not logged in. Run \(account.loginHint), then /login.")
            case .expired:
                notice("Login expired. Run \(account.loginHint), then /login.")
            case .ok, .rateLimited, .failed:
                ForEach(account.windows) { window in
                    UsageMeter(window: window)
                }
                if let note = account.note {
                    notice(account.staleMinutes.map { "\(note) Showing a reading from \($0)m ago." } ?? note)
                }
            }
            Text(runsText)
                .font(Theme.text(11))
                .foregroundStyle(Theme.tertiary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private var runsText: String {
        guard account.runs24h > 0 else { return "No Lester runs in the last 24 hours" }
        let runs = account.runs24h == 1 ? "1 Lester run" : "\(account.runs24h) Lester runs"
        let cost = account.cost24h > 0 ? String(format: ", about $%.2f at API prices", account.cost24h) : ""
        return "\(runs) in the last 24 hours\(cost)"
    }

    private func notice(_ text: String) -> some View {
        Text(text)
            .font(Theme.text(12))
            .foregroundStyle(Theme.warning)
            .fixedSize(horizontal: false, vertical: true)
    }
}

private struct UsageMeter: View {
    let window: ClaudeAccountUsage.Window

    private var fraction: Double { min(max(window.percent / 100, 0), 1) }

    private var color: Color {
        switch window.percent {
        case 90...: Theme.danger
        case 75..<90: Theme.warning
        default: Theme.accent
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline) {
                Text(window.title)
                    .font(Theme.text(12))
                    .foregroundStyle(Theme.secondary)
                Spacer()
                Text("\(Int(window.percent.rounded()))%")
                    .font(Theme.numeric(12, .medium))
                if let resetsAt = window.resetsAt {
                    Text(Self.resetText(resetsAt))
                        .font(Theme.text(11))
                        .foregroundStyle(Theme.tertiary)
                }
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.track)
                    Capsule().fill(color).frame(width: proxy.size.width * fraction)
                }
            }
            .frame(height: 5)
        }
    }

    private static func resetText(_ date: Date) -> String {
        let calendar = Calendar.current
        let time = date.formatted(date: .omitted, time: .shortened)
        if calendar.isDateInToday(date) { return "resets \(time)" }
        if calendar.isDateInTomorrow(date) { return "resets tomorrow \(time)" }
        return "resets \(date.formatted(.dateTime.weekday(.abbreviated))) \(time)"
    }
}
