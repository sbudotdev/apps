import Foundation

/// A scanner that answers with a tree made in memory.
nonisolated struct FakeScanner: FileScanning {
    var tree: DiskNode = FakeTree.home()
    var unreadableCount = 0
    var error: ScanError?
    /// Never finishes until cancelled, to hold the "in corso" state.
    var hangs = false

    @concurrent
    func scan(_ url: URL, onProgress: @escaping @Sendable (ScanProgress) -> Void) async throws -> ScanResult {
        if let error { throw error }
        let count = tree.itemCount
        onProgress(ScanProgress(items: count / 2, size: tree.size / 2))
        while hangs {
            try await Task.sleep(for: .milliseconds(20))
        }
        try Task.checkCancellation()
        return ScanResult(root: tree, itemCount: count, unreadableCount: unreadableCount)
    }
}
