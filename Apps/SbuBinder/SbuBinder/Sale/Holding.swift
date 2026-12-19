import Foundation

/// An entry's values, free of the store: what duplicates and exports are worked out on.
nonisolated struct Holding: Sendable, Hashable {
    let copy: CopyKey
    var quantity: Int
    var price: Decimal?
}

extension Holding {
    @MainActor
    init(_ entry: CollectionEntry) {
        self.init(
            copy: CopyKey(game: entry.game, cardID: entry.cardID, language: entry.language, finish: entry.finish,
                          condition: CardCondition(rawValue: entry.condition) ?? .nearMint),
            quantity: entry.quantity,
            price: entry.price
        )
    }
}
