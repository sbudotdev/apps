import Testing
@testable import SbuBinder

@Suite(.enabled(if: BundledCatalog.isBuilt, BundledCatalog.missing))
@MainActor
struct FinishChoiceTests {
    let library = Library()

    @Test func aCardWithBothFinishesOffersTheChoice() {
        #expect(library.offersFinishChoice(among: ["1"]))
        #expect(library.offersFinishChoice(among: ["205", "1"]))
    }

    @Test func aCardWithOneFinishOffersNone() {
        #expect(!library.offersFinishChoice(among: ["205"]))
        #expect(!library.offersFinishChoice(among: ["659"]))
    }

    @Test func onlyFoilCardsAreFoilOnly() {
        #expect(library.isFoilOnly(among: ["205"]))
        #expect(!library.isFoilOnly(among: ["205", "1"]))
        #expect(!library.isFoilOnly(among: ["659"]))
        #expect(!library.isFoilOnly(among: []))
    }

    @Test func aFinishTheCardNeverHadComesBackAsTheOneItHas() {
        #expect(library.copy("205", language: "it", finish: "normal").finish == "foil")
        #expect(library.copy("1", language: "it", finish: "normal").finish == "normal")
    }
}
