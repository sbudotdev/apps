import Foundation
import SwiftData

/// How many copies of one card, in one finish and one language, a collection holds.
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
    var quantity: Int = 0
    /// When a copy was last added, so the collection lists the latest first.
    var updatedAt: Date = Date.now
    var collection: CardCollection?

    init(game: String, cardID: String, language: String, finish: String, quantity: Int, collection: CardCollection) {
        self.game = game
        self.cardID = cardID
        self.language = language
        self.finish = finish
        self.quantity = quantity
        self.collection = collection
    }
}
