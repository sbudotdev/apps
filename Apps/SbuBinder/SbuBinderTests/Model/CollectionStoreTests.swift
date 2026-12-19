import Foundation
import SwiftData
import Testing
@testable import SbuBinder

@MainActor
struct CollectionStoreTests {
    let container: ModelContainer
    let store: CollectionStore

    init() throws {
        container = try .binder(inMemory: true)
        store = CollectionStore(context: container.mainContext)
    }

    private func copy(_ id: String, finish: String = "normal", language: String = "it", condition: CardCondition = .nearMint) -> CopyKey {
        CopyKey(game: "lorcana", cardID: id, language: language, finish: finish, condition: condition)
    }

    private func entries() throws -> [CollectionEntry] {
        try container.mainContext.fetch(FetchDescriptor<CollectionEntry>())
    }

    @Test func aSecondCopyRaisesTheQuantity() throws {
        store.add(copy("1"))
        store.add(copy("1"), quantity: 2)
        #expect(try entries().map(\.quantity) == [3])
    }

    @Test(arguments: [("foil", "it", CardCondition.nearMint), ("normal", "en", .nearMint), ("normal", "it", .good)])
    func finishLanguageAndConditionKeepCopiesApart(finish: String, language: String, condition: CardCondition) throws {
        store.add(copy("1"))
        store.add(copy("1", finish: finish, language: language, condition: condition))
        #expect(try entries().count == 2)
    }

    @Test func removingTheLastCopyDeletesTheEntry() throws {
        let entry = store.add(copy("1"), quantity: 2)
        store.remove(oneOf: entry)
        #expect(entry.quantity == 1)
        store.remove(oneOf: entry)
        #expect(try entries().isEmpty)
    }

    @Test func aFinishTheCardNeverHadIsCorrectedWithoutLosingCopies() throws {
        store.add(copy("205"), quantity: 2)
        store.add(copy("205", finish: "foil"))
        store.add(copy("1"))
        store.correctFinishes { $0 == "205" ? ["foil"] : ["normal", "foil"] }
        let enchanted = try entries().filter { $0.cardID == "205" }
        #expect(enchanted.map(\.finish) == ["foil"])
        #expect(enchanted.map(\.quantity) == [3])
        #expect(store.entry(copy("1"))?.quantity == 1)
    }
}
