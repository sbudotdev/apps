/// How far a scan has got.
nonisolated struct ScanProgress: Sendable, Equatable {
    var items = 0
    var size: Int64 = 0
}
