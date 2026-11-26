import Foundation

struct AgendaItem: Codable, Identifiable, Equatable, Sendable {
    enum Status: String, Codable, Sendable {
        case open
        case building
        case done
    }

    let id: String
    let text: String
    let repo: String?
    let status: Status
    let createdAt: String
    let sessionId: String?

    var createdDate: Date {
        AgendaItem.isoFormatter.date(from: createdAt) ?? AgendaItem.plainFormatter.date(from: createdAt) ?? .distantPast
    }

    private static let isoFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private static let plainFormatter = ISO8601DateFormatter()
}

struct AgendaFile: Codable, Sendable {
    let items: [AgendaItem]
}
