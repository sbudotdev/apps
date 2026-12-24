/// Why a scan stopped before the end.
nonisolated enum ScanError: Error, Equatable {
    /// The folder is not there: never was, or its volume was ejected.
    case unreachable
}
