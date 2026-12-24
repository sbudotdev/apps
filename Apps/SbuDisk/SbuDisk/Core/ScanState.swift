/// Where the analysis of one volume or folder is.
nonisolated enum ScanState: Sendable, Equatable {
    case scanning(ScanProgress)
    /// Stopped before the end: the volume was ejected or the folder is gone.
    case stopped
    /// Finished: its map can be opened.
    case done
}
