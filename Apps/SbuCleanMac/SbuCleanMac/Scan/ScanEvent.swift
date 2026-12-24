/// What a running scan tells the app, in order.
nonisolated enum ScanEvent: Sendable {
    /// Everything the sources hold, before any comparison.
    case listed([PhotoItem])
    /// An item read: its details filled in, and the pairs it makes with the items read before.
    case read(PhotoItem, pairs: [MatchPair])
    /// Pairs of files with the same content.
    case pairs([MatchPair])
}
