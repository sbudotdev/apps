import Testing
@testable import SbuBinder

/// Runs against the real catalog: rebuild it with Tools/cards/build_lorcana.py after changing the script.
@Suite(.enabled(if: BundledCatalog.isBuilt, BundledCatalog.missing))
struct SaleCardTests {
    let catalog: CardCatalog

    init() throws {
        catalog = try #require(CardCatalog.bundled(.lorcana, language: "it"))
    }

    @Test func anOrdinaryCardGoesByItsEnglishName() throws {
        let ariel = try #require(catalog.saleCard(id: "1"))
        #expect(ariel.name == "Ariel - On Human Legs")
        #expect(ariel.rarity == "Uncommon")
        #expect(ariel.finishes == ["normal", "foil"])
        #expect(ariel.cardmarketID == 727081)
        #expect(ariel.expansion == "The-First-Chapter")
        #expect(ariel.version == nil)
        #expect(!ariel.isNameRepeated)
    }

    @Test func anEnchantedIsFoilOnlyAndSharesItsName() throws {
        let plain = try #require(catalog.saleCard(id: "5"))
        let enchanted = try #require(catalog.saleCard(id: "205"))
        #expect(plain.name == enchanted.name)
        #expect(enchanted.finishes == ["foil"])
        #expect([plain.version, enchanted.version] == [1, 2])
        #expect(plain.isNameRepeated && enchanted.isNameRepeated)
    }

    /// "What Else Can I Do?" has two printings and no version in either link.
    @Test(arguments: ["2878", "2952"]) func aRepeatedNameWithoutAVersionIsStillRepeated(id: String) throws {
        let card = try #require(catalog.saleCard(id: id))
        #expect(card.version == nil)
        #expect(card.isNameRepeated)
    }

    /// "Lantern" is inside "Rose Lantern"; the other two are taken for their V.1 even with the version.
    @Test(arguments: [("1968", true), ("1884", true), ("2152", true), ("1", false), ("5", false)])
    func aNameTheExtensionCanTakeForAnotherHasALookalike(id: String, expected: Bool) throws {
        #expect(try #require(catalog.saleCard(id: id)).hasLookalike == expected)
    }

    @Test func everyCardHasAFinish() {
        let without = catalog.setCodes().keys.filter { catalog.saleCard(id: $0)?.finishes.isEmpty != false }
        #expect(without.isEmpty, "\(without.prefix(10))")
    }
}
