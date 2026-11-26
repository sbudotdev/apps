import Foundation
import SwiftData

/// Adds and removes copies in a collection, and takes back the last add.
@MainActor
struct CollectionStore {
    let context: ModelContext

    /// One more copy; the entry it went into, to undo it.
    @discardableResult
    func add(_ copy: CopyKey, to collection: CardCollection) -> CollectionEntry {
        if let entry = entry(copy, in: collection) {
            entry.quantity += 1
            entry.updatedAt = .now
            save()
            return entry
        }
        let new = CollectionEntry(game: copy.game, cardID: copy.cardID, language: copy.language, finish: copy.finish, quantity: 1, collection: collection)
        context.insert(new)
        save()
        return new
    }

    /// Where the collection keeps this copy, if it holds one.
    func entry(_ copy: CopyKey, in collection: CardCollection) -> CollectionEntry? {
        (collection.entries ?? []).first {
            $0.game == copy.game && $0.cardID == copy.cardID && $0.language == copy.language && $0.finish == copy.finish
        }
    }

    /// One copy fewer; the entry goes when none are left.
    func remove(oneOf entry: CollectionEntry) {
        entry.quantity -= 1
        if entry.quantity <= 0 { context.delete(entry) }
        save()
    }

    func setQuantity(_ quantity: Int, of entry: CollectionEntry) {
        if quantity <= 0 {
            context.delete(entry)
        } else {
            entry.quantity = quantity
        }
        save()
    }

    func delete(_ collection: CardCollection) {
        context.delete(collection)
        save()
    }

    private func save() {
        // A failed save leaves the change in the context, where autosave retries it.
        try? context.save()
    }
}
