import Foundation

/// A copy of the store as it was before this version first opened it, in case the migration goes wrong.
nonisolated enum StoreBackup {
    /// Where the copy of `store` goes: a folder beside it.
    static func folder(for store: URL) -> URL {
        store.deletingLastPathComponent().appending(path: "Prima della 2.0", directoryHint: .isDirectory)
    }

    /// Copies the store and its journal, unless a copy is already there: only the first one predates the migration.
    static func copyOnce(_ store: URL) throws {
        let files = FileManager.default
        let folder = folder(for: store)
        guard files.fileExists(atPath: store.path(percentEncoded: false)),
              !files.fileExists(atPath: folder.path(percentEncoded: false)) else { return }
        // Copied under another name first: a folder left half full must not pass for a good copy.
        let partial = folder.appendingPathExtension("parziale")
        try? files.removeItem(at: partial)
        try files.createDirectory(at: partial, withIntermediateDirectories: true)
        for suffix in ["", "-wal", "-shm"] {
            let source = store.deletingLastPathComponent().appending(path: store.lastPathComponent + suffix)
            guard files.fileExists(atPath: source.path(percentEncoded: false)) else { continue }
            try files.copyItem(at: source, to: partial.appending(path: source.lastPathComponent))
        }
        try files.moveItem(at: partial, to: folder)
    }
}
