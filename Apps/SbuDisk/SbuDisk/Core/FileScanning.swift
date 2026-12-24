import Foundation

/// Reads the allocated sizes of a whole tree. The file system sits behind this, so tests run on fakes.
nonisolated protocol FileScanning: Sendable {
    /// Scans `url` off the main actor.
    /// - Parameters:
    ///   - url: A folder or a volume.
    ///   - onProgress: Called now and then with the items and bytes read so far.
    /// - Throws: `CancellationError` when the task is cancelled, `ScanError` when the folder is gone.
    func scan(_ url: URL, onProgress: @escaping @Sendable (ScanProgress) -> Void) async throws -> ScanResult
}
