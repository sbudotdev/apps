import Foundation
import Testing
@testable import SbuBinder

/// Runs against the real catalog in the app bundle: build it first with Tools/cards/build_lorcana.py.
@Suite(.enabled(if: BundledCatalog.isBuilt, BundledCatalog.missing))
struct CardCatalogTests {
    let catalog: CardCatalog

    init() throws {
        let url = try #require(Bundle.main.url(forResource: GamePack.lorcana.catalogResource, withExtension: "sqlite"),
                               "No catalog in the bundle: run python3 Tools/cards/build_lorcana.py")
        catalog = try CardCatalog(url: url, language: "it")
    }

    /// The app's parser and the build script must agree on every printed line, in every language.
    @Test func everyPrintedLineReadsBackToItsCard() throws {
        let url = try #require(Bundle.main.url(forResource: "lorcana", withExtension: "sqlite"))
        let reader = try SQLiteReader(url: url)
        let rows = try reader.rows("SELECT full_identifier, line_key, lang FROM card_text WHERE line_key IS NOT NULL") {
            ($0.text(0) ?? "", $0.text(1) ?? "", $0.text(2) ?? "")
        }
        #expect(rows.count > 10_000)
        let wrong = rows.filter { LorcanaLine.read($0.0) != LineReading(key: $0.1, language: $0.2) }
        #expect(wrong.isEmpty, "\(wrong.prefix(10))")
    }

    @Test func findsACardByItsLine() throws {
        let ids = catalog.cardIDs(lineKey: "1/204|1")
        #expect(ids.count == 1)
        let id = try #require(ids.first)
        let card = try #require(catalog.card(id: id))
        #expect(card.name == "Ariel")
        #expect(card.setCode == "1")
    }

    @Test func aSetListsEveryCardInNumberOrder() throws {
        let cards = catalog.cards(inSet: "1")
        let set = try #require(catalog.sets().first { $0.code == "1" })
        let main = catalog.mainCardIDs()
        // The First Chapter: 204 cards and 12 Enchanted; its promos (P1, D23, 1TFC…) are filed apart.
        #expect(set.cardCount == 216)
        #expect(cards.filter { main.contains($0.id) }.count == set.cardCount)
        #expect(cards.count > set.cardCount)
        #expect(cards.first?.name == "Ariel")
        #expect(cards.map(\.number) == cards.map(\.number).sorted())
    }

    @Test func aPromoFindsItsCardByTheLinePrintedInEitherLanguage() {
        #expect(catalog.cardIDs(lineKey: "11/P3|9") == catalog.cardIDs(lineKey: "11/P3|1"))
        #expect(catalog.cardIDs(lineKey: "11/P3|9").count == 1)
    }

    @Test func keepsTheSourceRecordInEveryLanguage() throws {
        let data = try #require(catalog.sourceRecord(id: "1", language: "fr"))
        let record = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(record["fullIdentifier"] as? String == "1/204 • FR • 1")
    }

    @Test func aSharedPromoLineGivesEveryCard() {
        #expect(catalog.cardIDs(lineKey: "26/P2|7").count == 2)
    }

    @Test func showsItalianNamesWhenThereAreSome() throws {
        let hook = try #require(catalog.cards(ids: catalog.cardIDs(lineKey: "214/204|3")).first)
        #expect(hook.name == "Capitan Uncino")
        #expect(hook.printedLine == "214/204 • IT • 3")
    }

    @Test func fallsBackToEnglishForSetsNeverPrintedInItalian() throws {
        let ariel = try #require(catalog.card(id: "1"))
        #expect(ariel.printedLine == "1/204 • EN • 1")
    }

    @Test(arguments: ["capitan uncino", "Captain Hook", "uncino", "ARIEL"])
    func searchesNamesInEveryLanguage(query: String) {
        #expect(!catalog.search(query).isEmpty)
    }

    @Test func listsSetsInReleaseOrderWithItalianNames() throws {
        let sets = catalog.sets()
        #expect(sets.first?.code == "1")
        #expect(sets.last?.code.hasPrefix("Q") == true)
        let third = try #require(sets.first { $0.code == "3" })
        #expect(third.name == "Nelle Terre d'Inchiostro")
        #expect(third.cardCount > 200)
    }

    @Test func everyCardHasAThumbnailAndAPrint() throws {
        #expect(catalog.thumbnail(id: "1").map { $0.count > 2_000 } == true)
        let prints = catalog.featurePrints()
        #expect(prints.count > 3_000)
        #expect(Set(prints.map(\.print.count)) == [768])
    }
}
