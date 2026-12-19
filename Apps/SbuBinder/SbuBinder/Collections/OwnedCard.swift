/// One card of a collection as the grid shows it: every copy counted, whatever finish or language.
nonisolated struct OwnedCard: Sendable, Hashable, Identifiable {
    var id: String { cardID }
    let cardID: String
    let setCode: String
    let number: Int
    let copies: Int
    let hasFoil: Bool

    /// The collection's cards grouped by set, in the catalog's set order, each set by card number.
    static func sections(_ cards: [OwnedCard], sets: [CardSet]) -> [(set: CardSet, cards: [OwnedCard])] {
        let bySet = Dictionary(grouping: cards, by: \.setCode)
        return sets.compactMap { set in
            bySet[set.code].map { (set, $0.sorted { ($0.number, $0.cardID) < ($1.number, $1.cardID) }) }
        }
    }
}
