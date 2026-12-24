import Foundation
import Synchronization

/// A Trash that only remembers what it was given.
nonisolated final class FakeTrasher: FileTrashing, Sendable {
    private let state = Mutex<[URL]>([])
    /// Names that are in use, and names that are no longer on disk.
    let busy: Set<String>
    let missing: Set<String>

    init(busy: Set<String> = [], missing: Set<String> = []) {
        self.busy = busy
        self.missing = missing
    }

    var trashed: [URL] {
        state.withLock { $0 }
    }

    func trash(_ url: URL) throws {
        if missing.contains(url.lastPathComponent) { throw CocoaError(.fileNoSuchFile) }
        if busy.contains(url.lastPathComponent) { throw CocoaError(.fileWriteNoPermission) }
        state.withLock { $0.append(url) }
    }
}
