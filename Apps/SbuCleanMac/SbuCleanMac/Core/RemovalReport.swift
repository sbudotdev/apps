/// What a removal did: what went to the Trash or to Recently Deleted, and what stayed.
nonisolated struct RemovalReport: Equatable, Sendable {
    var removed: [PhotoItem] = []
    var skipped: [SkippedItem] = []

    var freedBytes: Int64 {
        removed.reduce(0) { $0 + $1.byteSize }
    }
}
