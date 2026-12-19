import CoreData

/// A copy of 1.0's store as it was before this version first opened it, in case the migration goes wrong.
nonisolated enum StoreBackup {
    /// Where the copy of `store` goes: a folder beside it.
    static func folder(for store: URL) -> URL {
        store.deletingLastPathComponent().appending(path: "Prima della 2.0", directoryHint: .isDirectory)
    }

    /// Copies a store of 1.0 and its journal, unless a copy is already there: only the first one predates the migration.
    static func copyOnce(_ store: URL) throws {
        let files = FileManager.default
        let folder = folder(for: store)
        guard files.fileExists(atPath: store.path(percentEncoded: false)),
              !files.fileExists(atPath: folder.path(percentEncoded: false)),
              try !isBlank(store), try holdsCollections(store) else { return }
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

    /// Whether nothing was ever written, as when the app is killed while creating its store: SwiftData starts it anew.
    private static func isBlank(_ store: URL) throws -> Bool {
        let files = FileManager.default
        let journal = store.path(percentEncoded: false) + "-wal"
        for path in [store.path(percentEncoded: false), journal] where files.fileExists(atPath: path) {
            guard try files.attributesOfItem(atPath: path)[.size] as? Int == 0 else { return false }
        }
        return true
    }

    /// Whether the store is still 1.0's, the only version with several collections. Reads without changing the file.
    private static func holdsCollections(_ store: URL) throws -> Bool {
        let metadata = try NSPersistentStoreCoordinator.metadataForPersistentStore(
            type: .sqlite, at: store, options: [NSReadOnlyPersistentStoreOption: true])
        guard let entities = metadata[NSStoreModelVersionHashesKey] as? [String: Any] else { throw CocoaError(.fileReadCorruptFile) }
        return entities["CardCollection"] != nil
    }
}
