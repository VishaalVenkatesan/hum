import Foundation

struct ClaudeAccountUsage: Decodable, Identifiable, Equatable {
    enum Status: String, Decodable {
        case ok
        case notLoggedIn = "not-logged-in"
        case expired
        case rateLimited = "rate-limited"
        case failed
    }

    struct Window: Decodable, Equatable, Identifiable {
        let key: String
        let percent: Double
        let resetsAt: Date?

        var id: String { key }

        var title: String {
            switch key {
            case "five_hour": "5 hours"
            case "seven_day": "Week"
            case "seven_day_opus": "Week, Opus"
            case "seven_day_sonnet": "Week, Sonnet"
            default: key
            }
        }

        private enum CodingKeys: String, CodingKey {
            case key, percent, resetsAt
        }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            key = try container.decode(String.self, forKey: .key)
            percent = try container.decode(Double.self, forKey: .percent)
            resetsAt = try container.decodeIfPresent(String.self, forKey: .resetsAt).flatMap(Self.parseDate)
        }

        private static func parseDate(_ value: String) -> Date? {
            let fractional = ISO8601DateFormatter()
            fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            return fractional.date(from: value) ?? ISO8601DateFormatter().date(from: value)
        }
    }

    let account: String
    let running: Bool
    let plan: String?
    let status: Status
    let note: String?
    let staleMinutes: Int?
    let windows: [Window]
    let runs24h: Int
    let cost24h: Double
    let loginHint: String

    var id: String { account }
}
