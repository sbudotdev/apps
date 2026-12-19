import Foundation
import SwiftData

/// The made-up collection previews, screenshots and UI tests run on.
enum SampleCollection {
    /// Catalog ids across a few sets, so the completion by set has rows.
    static let cardIDs = ["1", "2", "3", "12", "27", "108", "214", "215", "436", "468", "536"]

    @MainActor
    static func fill(_ context: ModelContext) {
        let store = CollectionStore(context: context)
        for (index, id) in cardIDs.enumerated() {
            store.add(CopyKey(game: GamePack.lorcana.id, cardID: id, language: index.isMultiple(of: 3) ? "en" : "it",
                              finish: index.isMultiple(of: 4) ? "foil" : "normal"), quantity: 1 + index % 2)
        }
    }
}
