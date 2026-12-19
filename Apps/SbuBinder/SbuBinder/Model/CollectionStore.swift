import Foundation
import SwiftData

/// Adds and removes copies in the collection, and takes back the last add.
@MainActor
struct CollectionStore {
    let context: ModelContext

    /// More copies of this kind; the entry they went into, to undo it.
    @discardableResult
    func add(_ copy: CopyKey, quantity: Int = 1) -> CollectionEntry {
        if let entry = entry(copy) {
            entry.quantity += quantity
            entry.updatedAt = .now
            save()
            return entry
        }
        let new = CollectionEntry(copy, quantity: quantity)
        context.insert(new)
        save()
        return new
    }

    /// Where the collection keeps this copy, if it holds one.
    func entry(_ copy: CopyKey) -> CollectionEntry? {
        let (game, cardID, language, finish, condition) = (copy.game, copy.cardID, copy.language, copy.finish, copy.condition.rawValue)
        let same = #Predicate<CollectionEntry> {
            $0.game == game && $0.cardID == cardID && $0.language == language && $0.finish == finish && $0.condition == condition
        }
        return try? context.fetch(FetchDescriptor(predicate: same)).first
    }

    /// One copy fewer; the entry goes when none are left.
    func remove(oneOf entry: CollectionEntry) {
        setQuantity(entry.quantity - 1, of: entry)
    }

    func setQuantity(_ quantity: Int, of entry: CollectionEntry) {
        if quantity <= 0 {
            context.delete(entry)
        } else {
            entry.quantity = quantity
        }
        save()
    }

    /// Moves copies saved in a finish their card was never printed in, like a "normal" Enchanted, to the one it has.
    /// - Parameter finishes: The finishes a card exists in, by card id.
    func correctFinishes(_ finishes: (String) -> [String]) {
        for entry in (try? context.fetch(FetchDescriptor<CollectionEntry>())) ?? [] {
            let printed = finishes(entry.cardID)
            guard let right = printed.first, !printed.contains(entry.finish) else { continue }
            let copy = CopyKey(game: entry.game, cardID: entry.cardID, language: entry.language, finish: right,
                               condition: CardCondition(rawValue: entry.condition) ?? .nearMint)
            if let other = self.entry(copy) {
                other.quantity += entry.quantity
                if other.price == nil { other.price = entry.price }
                context.delete(entry)
            } else {
                entry.finish = right
            }
        }
        save()
    }

    private func save() {
        // A failed save leaves the change in the context, where autosave retries it.
        try? context.save()
    }
}
