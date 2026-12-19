import Foundation
import Testing
@testable import SbuBinder

struct CardmarketExportTests {
    private func card(_ id: String, _ name: String, rarity: String, version: Int? = nil, repeated: Bool = false, lookalike: Bool = false, expansion: String? = "The-First-Chapter") -> SaleCard {
        SaleCard(id: id, name: name, rarity: rarity, finishes: ["normal", "foil"], cardmarketID: 1, cardmarketURL: nil,
                 expansion: expansion, version: version, isNameRepeated: repeated, hasLookalike: lookalike)
    }

    private var cards: [String: SaleCard] {
        ["1": card("1", "Ariel - On Human Legs", rarity: "Uncommon"),
         "5": card("5", "Hades - King of Olympus", rarity: "Rare", version: 1, repeated: true),
         "205": card("205", "Hades - King of Olympus", rarity: "Enchanted", version: 2, repeated: true),
         "1884": card("1884", "Stitch - Experiment 626", rarity: "Enchanted", version: 2, repeated: true, lookalike: true),
         "1968": card("1968", "Lantern", rarity: "Rare", lookalike: true),
         "2878": card("2878", "What Else Can I Do?", rarity: "Rare", repeated: true),
         "3236": card("3236", "Woody - Helping a Friend", rarity: "Uncommon", expansion: nil)]
    }

    private func draft(_ copies: [(id: String, finish: String, quantity: Int, price: Decimal?)]) -> SaleDraft {
        let holdings = copies.map { Holding(copy: CopyKey(game: "lorcana", cardID: $0.id, language: "it", finish: $0.finish), quantity: $0.quantity, price: $0.price) }
        return SaleDraft(holdings, prices: ["Uncommon": Decimal(string: "0.2")!, "Rare": 1]) { cards[$0] }
    }

    private func export(_ draft: SaleDraft, _ names: CardmarketExport.RepeatedNames) -> CardmarketExport {
        CardmarketExport(draft.lines, plainFinish: "normal", repeatedNames: names)
    }

    @Test func aCopysOwnPriceBeatsItsRaritys() {
        #expect(draft([("1", "normal", 1, 3), ("1", "foil", 1, nil)]).lines.map(\.price) == [3, Decimal(string: "0.2")!])
    }

    @Test func copiesWithoutAPriceOrACardAreCountedAndLeftOut() {
        let draft = draft([("205", "foil", 2, nil), ("1", "normal", 1, 0), ("9999", "normal", 4, 1)])
        #expect(draft.lines.isEmpty)
        #expect(draft.copiesWithoutPrice == 3)
        #expect(draft.unknownCopies == 4)
    }

    @Test func foilsHaveAFileOfTheirOwnAndPricesAPoint() {
        let files = export(draft([("1", "normal", 2, nil), ("1", "foil", 1, 3)]), .byHand).files
        #expect(files.map(\.name) == ["cardmarket-The-First-Chapter.csv", "cardmarket-The-First-Chapter-foil.csv"])
        #expect(files.first?.text == """
            name,quantity,price,language,condition,comment
            Ariel - On Human Legs,2,0.2,Italian,Near Mint,

            """)
    }

    @Test func aNameAnotherCardSharesNeverGoesOutAlone() {
        let byHand = export(draft([("5", "normal", 1, nil), ("205", "foil", 1, 80)]), .byHand)
        #expect(byHand.files.isEmpty)
        #expect(byHand.byHand.map(\.card.id) == ["5", "205"])

        let versioned = export(draft([("5", "normal", 1, nil), ("205", "foil", 1, 80)]), .withVersion)
        #expect(versioned.byHand.isEmpty)
        #expect(versioned.files.contains { $0.text.contains("Hades - King of Olympus (V.1),1,1,") })
        #expect(versioned.files.contains { $0.text.contains("Hades - King of Olympus (V.2),1,80,") })
    }

    @Test(arguments: ["2878", "3236"]) func withoutAVersionOrAnExpansionItIsAlwaysByHand(id: String) {
        let result = export(draft([(id, "normal", 1, nil)]), .withVersion)
        #expect(result.files.isEmpty)
        #expect(result.byHand.count == 1)
    }

    @Test(arguments: ["1884", "1968"], [CardmarketExport.RepeatedNames.byHand, .withVersion])
    func aNameLikeAnotherIsAlwaysByHand(id: String, names: CardmarketExport.RepeatedNames) {
        let result = export(draft([(id, "normal", 1, 2)]), names)
        #expect(result.files.isEmpty)
        #expect(result.byHand.map(\.card.id) == [id])
    }

    @Test func aFieldWithACommaOrAQuoteIsQuoted() {
        #expect(CSVLine.of(["a,b", "say \"hi\"", "plain"]) == "\"a,b\",\"say \"\"hi\"\"\",plain")
    }

    @Test func aSecondExportLeavesNoOldFile() throws {
        let parent = URL.temporaryDirectory.appending(path: UUID().uuidString)
        _ = try ExportFolder.write([ExportFile(name: "a.csv", text: "a", copies: 1)], in: parent)
        let urls = try ExportFolder.write([ExportFile(name: "b.csv", text: "b", copies: 1)], in: parent)
        let folder = try #require(urls.first).deletingLastPathComponent()
        #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path(percentEncoded: false)) == ["b.csv"])
    }
}
