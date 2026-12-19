import Testing
@testable import SbuBinder

struct SparesTests {
    private func held(_ id: String, _ quantity: Int, finish: String = "normal", language: String = "it", condition: CardCondition = .nearMint) -> Holding {
        Holding(copy: CopyKey(game: "lorcana", cardID: id, language: language, finish: finish, condition: condition), quantity: quantity)
    }

    private func spares(_ holdings: [Holding], keeping: Int = 1) -> [Holding] {
        Spares.of(holdings, keeping: keeping, plainFinish: "normal", language: "it")
    }

    @Test func aSingleCopyIsNeverSpare() {
        #expect(spares([held("1", 1), held("2", 1)]).isEmpty)
    }

    @Test func theFoilStaysAndThePlainCopiesGo() {
        #expect(spares([held("1", 2), held("1", 1, finish: "foil")]) == [held("1", 2)])
    }

    @Test func theBestConditionStays() {
        let worn = held("1", 1, condition: .played)
        #expect(spares([worn, held("1", 1, language: "en")]) == [worn])
    }

    @Test func atEqualConditionTheAppsLanguageStays() {
        let english = held("1", 1, language: "en")
        #expect(spares([english, held("1", 1)]) == [english])
    }

    @Test(arguments: [(1, 4), (2, 3), (4, 1)]) func keepsAsManyAsAsked(keeping: Int, left: Int) {
        #expect(spares([held("1", 5)], keeping: keeping).map(\.quantity) == [left])
    }
}
