import Foundation
import SwiftData

/// The store as shipped in 1.0: several named collections. Frozen: only the migration reads it.
nonisolated enum BinderSchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)
    static var models: [any PersistentModel.Type] { [CardCollection.self, CollectionEntry.self] }

    @Model
    final class CardCollection {
        var name: String = ""
        var createdAt: Date = Date.now
        @Relationship(deleteRule: .cascade, inverse: \CollectionEntry.collection)
        var entries: [CollectionEntry]? = []

        init(name: String) {
            self.name = name
        }
    }

    @Model
    final class CollectionEntry {
        var game: String = ""
        var cardID: String = ""
        var language: String = ""
        var finish: String = ""
        var quantity: Int = 0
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
}
