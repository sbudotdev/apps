/// Where the search is.
nonisolated enum ScanPhase: Equatable, Sendable {
    /// Nothing searched yet.
    case idle
    case scanning
    case paused
    /// Finished or stopped: the groups found are the results.
    case done
}
