/// A set of a pack's catalog: its code, its name in the shown language and how many cards it has.
nonisolated struct CardSet: Sendable, Hashable, Identifiable {
    var id: String { code }
    let code: String
    let name: String
    /// Every card the catalog lists in the set, Enchanted and promos included.
    let cardCount: Int
}
