import Foundation

/// The descriptor cache on disk, as Settings sees it: how much it weighs, and emptying it.
nonisolated enum CacheFolder {
    static func byteSize(of store: AnalysisStore) -> Int64 {
        let urls = (try? FileManager.default.contentsOfDirectory(at: store.folder, includingPropertiesForKeys: [.fileSizeKey])) ?? []
        return urls.reduce(0) { $0 + Int64((try? $1.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0) }
    }

    /// Removes the cache files: only descriptors the app wrote itself, the next search rebuilds them.
    static func empty(_ store: AnalysisStore) {
        try? FileManager.default.removeItem(at: store.folder)
    }
}
