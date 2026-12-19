import Foundation
import SwiftData

/// How many copies of one card you own in one finish, language and condition. All the entries together
/// are the collection.
///
/// Knows nothing of any game: `game` is a pack's id, `cardID` the code of the card in that pack's
/// catalog, `finish` one of the pack's finishes.
@Model
final class CollectionEntry {
    var game: String = ""
    var cardID: String = ""
    /// Lowercased ISO 639-1 code of the printed copy, like `it`.
    var language: String = ""
    var finish: String = ""
    /// A `CardCondition` raw value.
    var condition: String = "NM"
    var quantity: Int = 0
    /// Your price for one copy, in euro; `nil` when the rarity's price applies.
    var price: Decimal?
    /// When a copy was last added, so the latest come first.
    var updatedAt: Date = Date.now

    init(_ copy: CopyKey, quantity: Int) {
        game = copy.game
        cardID = copy.cardID
        language = copy.language
        finish = copy.finish
        condition = copy.condition.rawValue
        self.quantity = quantity
    }
}
