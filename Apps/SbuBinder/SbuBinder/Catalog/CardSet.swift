/// A set of a pack's catalog: its code, its name in the shown language and how many cards it has.
nonisolated struct CardSet: Sendable, Hashable, Identifiable {
    var id: String { code }
    let code: String
    let name: String
    /// The set's own cards, Enchanted included: what completing it means. Promos filed under it are apart.
    let cardCount: Int
}
