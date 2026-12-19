import Foundation

/// What the shops know about a catalog card.
nonisolated struct SaleCard: Sendable, Hashable {
    let id: String
    /// The full English name, the one shops match on: "Elsa - The Fifth Spirit".
    let name: String
    let rarity: String
    /// The finishes the card was printed in, by the pack's ids.
    let finishes: [String]
    let cardmarketID: Int?
    let cardmarketURL: URL?
    /// Cardmarket's own expansion, like `Shimmering-Skies`: promos are filed apart from their set.
    let expansion: String?
    /// The number Cardmarket tells cards of one name apart with: 2 for "V.2".
    let version: Int?
    /// Whether the expansion has another card of this name, usually the Enchanted print.
    let isNameRepeated: Bool
    /// Whether the browser extension can take this card for one with a similar name: "Lantern" for "Rose Lantern".
    let hasLookalike: Bool
}
