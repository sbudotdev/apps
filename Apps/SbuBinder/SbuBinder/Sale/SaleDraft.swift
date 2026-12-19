import Foundation

/// What an export starts from: each holding matched to its card and its price.
nonisolated struct SaleDraft: Sendable, Hashable {
    private(set) var lines: [SaleLine] = []
    /// Copies left out because neither they nor their rarity has a price.
    private(set) var copiesWithoutPrice = 0
    /// Copies left out because the catalog no longer has their card.
    private(set) var unknownCopies = 0

    var copies: Int { lines.reduce(0) { $0 + $1.quantity } }

    /// - Parameters:
    ///   - prices: Euro for one copy, by rarity. A holding's own price wins.
    ///   - card: The catalog's sale data, by card id.
    init(_ holdings: [Holding], prices: [String: Decimal], card: (String) -> SaleCard?) {
        for holding in holdings {
            guard let card = card(holding.copy.cardID) else {
                unknownCopies += holding.quantity
                continue
            }
            guard let price = holding.price ?? prices[card.rarity], price > 0 else {
                copiesWithoutPrice += holding.quantity
                continue
            }
            lines.append(SaleLine(card: card, language: holding.copy.language, finish: holding.copy.finish,
                                  condition: holding.copy.condition, quantity: holding.quantity, price: price))
        }
    }
}
