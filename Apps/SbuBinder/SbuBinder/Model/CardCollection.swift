import Foundation
import SwiftData

/// A named collection of cards, like "Raccoglitore blu" or "Doppioni".
@Model
final class CardCollection {
    var name: String = ""
    var createdAt: Date = Date.now
    @Relationship(deleteRule: .cascade, inverse: \CollectionEntry.collection)
    var entries: [CollectionEntry]? = []

    init(name: String, createdAt: Date = .now) {
        self.name = name
        self.createdAt = createdAt
    }

    /// Copies held, every card, finish and language counted.
    var copyCount: Int {
        (entries ?? []).reduce(0) { $0 + $1.quantity }
    }
}
