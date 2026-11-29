import Foundation
import Observation

@MainActor
@Observable
final class ClaudeUsageStore {
    private(set) var accounts: [ClaudeAccountUsage] = []
    private(set) var updatedAt: Date?
    private(set) var isLoading = false
    private(set) var error: String?

    private static let freshFor: TimeInterval = 120

    func refreshIfStale() async {
        guard updatedAt.map({ Date().timeIntervalSince($0) > Self.freshFor }) ?? true else { return }
        await refresh()
    }

    func refresh() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        switch await LesterCLI.usage() {
        case .success(let accounts):
            self.accounts = accounts
            updatedAt = Date()
            error = nil
        case .failure(let failure):
            error = failure.message
        }
    }
}
