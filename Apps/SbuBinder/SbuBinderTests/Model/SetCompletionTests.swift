import Testing
@testable import SbuBinder

struct SetCompletionTests {
    @Test func countsDistinctCardsPerSetInCatalogOrder() {
        let sets = [CardSet(code: "1", name: "Il Primo Capitolo", cardCount: 216), CardSet(code: "2", name: "L'ascesa dei Floodborn", cardCount: 216)]
        let completion = SetCompletion.of(ownedCardIDs: ["10", "11", "300", "999"], sets: sets, setOfCard: ["10": "1", "11": "1", "300": "2"])
        #expect(completion.map(\.owned) == [2, 1])
        #expect(completion.map(\.cardSet.code) == ["1", "2"])
    }

    @Test func leavesOutSetsWithNothingOwned() {
        let sets = [CardSet(code: "1", name: "", cardCount: 216), CardSet(code: "2", name: "", cardCount: 216)]
        #expect(SetCompletion.of(ownedCardIDs: ["10"], sets: sets, setOfCard: ["10": "2"]).map(\.cardSet.code) == ["2"])
    }
}
