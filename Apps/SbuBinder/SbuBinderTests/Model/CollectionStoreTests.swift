import Foundation
import SwiftData
import Testing
@testable import SbuBinder

@MainActor
struct CollectionStoreTests {
    let container: ModelContainer
    let store: CollectionStore
    let collection: CardCollection

    init() throws {
        container = try .binder(inMemory: true)
        store = CollectionStore(context: container.mainContext)
        collection = CardCollection(name: "Raccoglitore")
        container.mainContext.insert(collection)
    }

    private func copy(_ id: String, finish: String = "normal", language: String = "it") -> CopyKey {
        CopyKey(game: "lorcana", cardID: id, language: language, finish: finish)
    }

    @Test func aSecondCopyRaisesTheQuantity() {
        store.add(copy("1"), to: collection)
        store.add(copy("1"), to: collection)
        #expect(collection.entries?.count == 1)
        #expect(collection.copyCount == 2)
    }

    @Test(arguments: [("foil", "it"), ("normal", "en")])
    func finishAndLanguageKeepCopiesApart(finish: String, language: String) {
        store.add(copy("1"), to: collection)
        store.add(copy("1", finish: finish, language: language), to: collection)
        #expect(collection.entries?.count == 2)
    }

    @Test func removingTheLastCopyDeletesTheEntry() throws {
        let entry = store.add(copy("1"), to: collection)
        store.add(copy("1"), to: collection)
        store.remove(oneOf: entry)
        #expect(entry.quantity == 1)
        store.remove(oneOf: entry)
        let left = try container.mainContext.fetchCount(FetchDescriptor<CollectionEntry>())
        #expect(left == 0)
    }

    @Test func deletingACollectionDeletesItsEntries() throws {
        store.add(copy("1"), to: collection)
        store.add(copy("2"), to: collection)
        store.delete(collection)
        let left = try container.mainContext.fetchCount(FetchDescriptor<CollectionEntry>())
        #expect(left == 0)
    }
}
