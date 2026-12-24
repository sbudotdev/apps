/// A marked item that was not removed, and why.
nonisolated struct SkippedItem: Hashable, Identifiable, Sendable {
    var item: PhotoItem
    var reason: RemovalSkip

    var id: String {
        item.id
    }
}
