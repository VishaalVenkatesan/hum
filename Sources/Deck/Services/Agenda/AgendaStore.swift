import Foundation
import Observation

@MainActor
@Observable
final class AgendaStore {
    private(set) var items: [AgendaItem] = []
    private(set) var busy: Set<String> = []
    private(set) var isAdding = false

    @ObservationIgnored var present: (@MainActor (Toast) -> Void)?
    @ObservationIgnored private var directoryWatcher: DispatchSourceFileSystemObject?
    @ObservationIgnored private var fileWatcher: DispatchSourceFileSystemObject?

    private static let directory = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".lester")
    private static let file = directory.appendingPathComponent("agenda.json")

    func start() {
        reload()
    }

    func reload() {
        if directoryWatcher == nil {
            directoryWatcher = watch(Self.directory)
        }
        fileWatcher?.cancel()
        fileWatcher = watch(Self.file)

        let loaded = (try? Data(contentsOf: Self.file))
            .flatMap { try? JSONDecoder().decode(AgendaFile.self, from: $0) }?
            .items
            .filter { $0.status != .done }
            .sorted { $0.createdDate > $1.createdDate } ?? []
        if loaded != items {
            items = loaded
        }
    }

    func add(_ text: String) async -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isAdding else { return false }
        isAdding = true
        defer { isAdding = false }
        return await perform(.add, trimmed)
    }

    func build(_ item: AgendaItem) async {
        await run(.build, on: item)
    }

    func markDone(_ item: AgendaItem) async {
        await run(.done, on: item)
    }

    func drop(_ item: AgendaItem) async {
        await run(.drop, on: item)
    }

    private func run(_ action: LesterCLI.Action, on item: AgendaItem) async {
        guard busy.insert(item.id).inserted else { return }
        defer { busy.remove(item.id) }
        await perform(action, item.id)
    }

    @discardableResult
    private func perform(_ action: LesterCLI.Action, _ argument: String) async -> Bool {
        let failure = await LesterCLI.agenda(action, argument)
        reload()
        guard let failure else { return true }
        present?(Toast(tag: "Agenda", title: "Couldn't \(action.rawValue) that", body: failure.message, tone: .alert, lifetime: .seconds(8), action: nil))
        return false
    }

    private func watch(_ url: URL) -> DispatchSourceFileSystemObject? {
        let descriptor = open(url.path, O_EVTONLY)
        guard descriptor >= 0 else { return nil }
        let source = DispatchSource.makeFileSystemObjectSource(fileDescriptor: descriptor, eventMask: [.write, .extend, .rename, .delete], queue: .main)
        source.setEventHandler { [weak self] in
            MainActor.assumeIsolated { self?.reload() }
        }
        source.setCancelHandler { close(descriptor) }
        source.resume()
        return source
    }
}
