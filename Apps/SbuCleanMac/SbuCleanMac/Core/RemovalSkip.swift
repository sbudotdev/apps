/// Why a marked item stayed where it was.
nonisolated enum RemovalSkip: String, CaseIterable, Sendable {
    /// No longer where the scan found it.
    case missing
    /// Its size or date changed since the scan: it may not be a copy any more.
    case changed
    /// The photo to keep of its group is gone or changed: removing the others could lose the picture.
    case keeperGone
    /// The volume has no Trash, and the app never erases for good.
    case noTrash
    /// The Photos dialog was declined.
    case declined
    case failed
}
