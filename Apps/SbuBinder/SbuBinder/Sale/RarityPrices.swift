import Foundation

/// The price for each rarity, as typed, kept for the next export.
nonisolated enum RarityPrices {
    /// The rarities one price can cover. Enchanted, Epic, Iconic and Special cards differ too much.
    static let rarities = ["Common", "Uncommon", "Rare", "Super Rare", "Legendary"]
    private static let key = "rarityPrices"

    static func load(from defaults: UserDefaults = .standard) -> [String: String] {
        defaults.dictionary(forKey: key) as? [String: String] ?? [:]
    }

    static func save(_ texts: [String: String], to defaults: UserDefaults = .standard) {
        defaults.set(texts, forKey: key)
    }

    /// Copies a rarity's price will also cover although they are foil: those with no price of their own.
    static func foilCopies(in holdings: [Holding], plainFinish: String, rarity: (String) -> String?) -> Int {
        holdings
            .filter { $0.copy.finish != plainFinish && $0.price == nil && rarity($0.copy.cardID).map(rarities.contains) == true }
            .reduce(0) { $0 + $1.quantity }
    }
}
