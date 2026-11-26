import Darwin
import Foundation
import Observation

@MainActor
@Observable
final class NetworkInfo {
    private(set) var localAddresses: [(interface: String, address: String)] = []
    private(set) var publicAddress: String?
    private(set) var isFetchingPublic = false

    func refreshLocal() {
        localAddresses = Self.interfaces()
    }

    func fetchPublic() async {
        isFetchingPublic = true
        defer { isFetchingPublic = false }
        guard let url = URL(string: "https://api.ipify.org") else { return }
        var request = URLRequest(url: url)
        request.timeoutInterval = 8
        guard let (data, _) = try? await URLSession.shared.data(for: request) else {
            publicAddress = "unavailable"
            return
        }
        publicAddress = String(decoding: data, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func interfaces() -> [(interface: String, address: String)] {
        var head: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&head) == 0, let first = head else { return [] }
        defer { freeifaddrs(head) }
        var results: [(interface: String, address: String)] = []
        for pointer in sequence(first: first, next: { $0.pointee.ifa_next }) {
            let entry = pointer.pointee
            guard let address = entry.ifa_addr, address.pointee.sa_family == UInt8(AF_INET) else { continue }
            let name = String(cString: entry.ifa_name)
            guard name.hasPrefix("en") || name.hasPrefix("utun") || name.hasPrefix("bridge") else { continue }
            var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            guard getnameinfo(address, socklen_t(address.pointee.sa_len), &host, socklen_t(host.count), nil, 0, NI_NUMERICHOST) == 0 else { continue }
            results.append((name, String(cString: host)))
        }
        return results
    }
}
