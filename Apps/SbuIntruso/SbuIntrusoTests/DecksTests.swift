import Testing
@testable import SbuIntruso

struct DecksTests {
    @Test func aWordComesBackOnlyAfterTheWholeDeck() {
        var decks = Decks()
        var rng = SeededGenerator(seed: 9)
        let first = (0..<50).map { _ in decks.next(in: "it/food", count: 50, using: &rng) }
        #expect(Set(first) == Set(0..<50))
        let second = (0..<50).map { _ in decks.next(in: "it/food", count: 50, using: &rng) }
        #expect(Set(second) == Set(0..<50))
    }

    @Test func aDeckThatChangedSizeIsShuffledAgain() {
        var decks = Decks()
        var rng = SeededGenerator(seed: 9)
        _ = decks.next(in: "custom", count: 20, using: &rng)
        let drawn = (0..<10).map { _ in decks.next(in: "custom", count: 10, using: &rng) }
        #expect(Set(drawn) == Set(0..<10))
    }

    @Test func decksAreSeparateByKey() {
        var decks = Decks()
        var rng = SeededGenerator(seed: 1)
        _ = (0..<3).map { _ in decks.next(in: "a", count: 3, using: &rng) }
        let other = (0..<3).map { _ in decks.next(in: "b", count: 3, using: &rng) }
        #expect(Set(other) == [0, 1, 2])
    }
}
