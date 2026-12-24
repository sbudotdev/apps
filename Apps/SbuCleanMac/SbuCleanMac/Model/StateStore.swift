import Foundation

/// The saved state as one JSON file in Application Support.
nonisolated struct StateStore: Sendable {
    let url: URL

    /// `SbuClean/state.json` in Application Support, or in `directory` for tests.
    init(directory: URL? = nil) {
        let base = directory ?? URL.applicationSupportDirectory.appending(path: "SbuClean", directoryHint: .isDirectory)
        url = base.appending(path: "state.json")
    }

    func load() -> SavedState {
        guard let data = try? Data(contentsOf: url), let state = try? JSONDecoder().decode(SavedState.self, from: data) else { return SavedState() }

        return state
    }

    func save(_ state: SavedState) {
        guard let data = try? JSONEncoder().encode(state) else { return }

        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? data.write(to: url, options: .atomic)
    }
}
