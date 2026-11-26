/// How much of each set a collection holds: distinct cards owned out of the set's cards.
nonisolated struct SetCompletion: Sendable, Hashable, Identifiable {
    var id: String { cardSet.code }
    let cardSet: CardSet
    let owned: Int

    /// The sets the collection has at least one card of, in the catalog's order.
    /// - Parameter setOfCard: Each catalog card's set code, by card id.
    static func of(ownedCardIDs: Set<String>, sets: [CardSet], setOfCard: [String: String]) -> [SetCompletion] {
        var owned: [String: Int] = [:]
        for id in ownedCardIDs {
            if let code = setOfCard[id] { owned[code, default: 0] += 1 }
        }
        return sets.compactMap { set in owned[set.code].map { SetCompletion(cardSet: set, owned: $0) } }
    }
}
