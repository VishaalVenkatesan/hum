import Foundation
import Observation

struct StorageTarget: Identifiable, Hashable {
    enum Kind {
        case folderContents
        case trash
    }

    let id: String
    let title: String
    let detail: String
    let path: String
    let kind: Kind
}

@MainActor
@Observable
final class StorageCleaner {
    private(set) var sizes: [String: Int64] = [:]
    private(set) var freeBytes: Int64?
    private(set) var isScanning = false
    private(set) var cleaning: Set<String> = []

    let targets: [StorageTarget]

    init() {
        let home = NSHomeDirectory()
        let candidates = [
            StorageTarget(id: "derived", title: "Xcode build data", detail: "DerivedData, rebuilt on next build", path: "\(home)/Library/Developer/Xcode/DerivedData", kind: .folderContents),
            StorageTarget(id: "caches", title: "App caches", detail: "Apps rebuild these as needed", path: "\(home)/Library/Caches", kind: .folderContents),
            StorageTarget(id: "npm", title: "npm cache", detail: "Downloaded packages", path: "\(home)/.npm/_cacache", kind: .folderContents),
            StorageTarget(id: "pnpm", title: "pnpm store", detail: "Downloaded packages", path: "\(home)/Library/pnpm/store", kind: .folderContents),
            StorageTarget(id: "bun", title: "Bun cache", detail: "Downloaded packages", path: "\(home)/.bun/install/cache", kind: .folderContents),
            StorageTarget(id: "trash", title: "Trash", detail: "Empties the Trash for good", path: "\(home)/.Trash", kind: .trash)
        ]
        targets = candidates.filter { FileManager.default.fileExists(atPath: $0.path) }
    }

    var reclaimable: Int64 { sizes.values.reduce(0, +) }

    func refreshFreeSpace() {
        freeBytes = Self.freeSpace()
    }

    func scan() async {
        guard !isScanning else { return }
        isScanning = true
        freeBytes = Self.freeSpace()
        await withTaskGroup(of: (String, Int64?).self) { group in
            for target in targets {
                group.addTask { (target.id, await Self.size(of: target.path)) }
            }
            for await (id, size) in group {
                sizes[id] = size
            }
        }
        isScanning = false
    }

    func clean(_ target: StorageTarget) async {
        guard !cleaning.contains(target.id) else { return }
        cleaning.insert(target.id)
        switch target.kind {
        case .folderContents:
            await Self.removeContents(of: target.path)
        case .trash:
            _ = await Shell.run("/usr/bin/osascript", ["-e", "tell application \"Finder\" to empty trash"])
        }
        sizes[target.id] = await Self.size(of: target.path)
        freeBytes = Self.freeSpace()
        cleaning.remove(target.id)
    }

    nonisolated private static func size(of path: String) async -> Int64? {
        let result = await Shell.run("/usr/bin/du", ["-sk", path])
        guard let kilobytes = result.output.split(whereSeparator: \.isWhitespace).first.flatMap({ Int64($0) }) else { return nil }
        return kilobytes * 1024
    }

    nonisolated private static func removeContents(of path: String) async {
        await Task.detached(priority: .utility) {
            let manager = FileManager.default
            let items = (try? manager.contentsOfDirectory(atPath: path)) ?? []
            for item in items {
                try? manager.removeItem(atPath: (path as NSString).appendingPathComponent(item))
            }
        }.value
    }

    nonisolated private static func freeSpace() -> Int64? {
        let values = try? URL(fileURLWithPath: NSHomeDirectory()).resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
        return values?.volumeAvailableCapacityForImportantUsage
    }
}
