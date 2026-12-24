/// A finished scan.
nonisolated struct ScanResult: Sendable {
    var root: DiskNode
    var itemCount: Int
    /// Folders the system refused to list.
    var unreadableCount: Int
}
