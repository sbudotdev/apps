/// What happened to the collected items when they were moved to the Trash.
nonisolated struct TrashReport: Sendable, Equatable {
    /// Items now in the Trash, and their bytes.
    var movedCount = 0
    var movedSize: Int64 = 0
    /// Items that were no longer on disk: skipped.
    var missingCount = 0
    /// Items that could not be moved: still collected, each with its reason.
    var failedCount = 0
}
