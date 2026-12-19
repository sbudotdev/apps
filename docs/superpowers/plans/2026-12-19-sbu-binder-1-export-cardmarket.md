# Sbu Binder, piano 1: una collezione e l'export per Cardmarket

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** dalle carte già salvate ai file CSV dei doppioni, divisi per espansione e con un prezzo per rarità, condivisi dall'iPhone e pronti per Cardmarket.

**Architecture:** il catalogo riceve una tabella con i dati di vendita di ogni carta. Lo schema V2 toglie le collezioni con nome e aggiunge condizione e prezzo alla Voce. Doppioni, prezzi e CSV sono tipi puri `nonisolated` che lavorano su `Holding`, una copia dei valori della Voce; le schermate li chiamano soltanto.

**Tech Stack:** Swift 6, SwiftUI, SwiftData, SbuKit, Swift Testing, XCUITest, XcodeGen, Python 3 (catalogo), iOS 17.

**Spec:** `docs/superpowers/specs/2026-12-19-sbu-binder-collezione-export-design.md`

I piani successivi si scrivono dopo questo: **2**, revisione carta per carta, CardNexus, Foglio completo e import; **3**, filtri, scheda carta, condizione e mazzi iniziali; **4**, iCloud.

## Global Constraints

- iOS 17, solo iPhone, portrait. Nessuna dipendenza oltre a SbuKit e ai framework Apple.
- Nessuna chiamata di rete, account o analytics. I link si aprono in Safari.
- `SWIFT_DEFAULT_ACTOR_ISOLATION: MainActor`: i tipi puri sono `nonisolated`. Un tipo per file.
- Solo token `SbuTheme`; una `SbuFigure` e un solo punto `.set` per schermata.
- Stringhe in italiano (chiave) e inglese in `Localizable.xcstrings`: seconda persona singolare, azioni all'infinito, niente emoji né punti esclamativi. `xcodebuild` non aggiorna il catalogo: le chiavi si aggiungono a mano.
- `#Preview` chiara e scura per ogni vista. Ogni controllo raggiungibile dai test ha un `accessibilityIdentifier`.
- Prima di scrivere Swift si caricano le skill elencate in `CLAUDE.md` (`swiftui-pro`, `swift-concurrency-pro`, `swift-testing-pro`; per il task 3 `swiftdata-pro`).
- I prezzi nei CSV usano il punto: l'estensione legge `0,10` come zero.
- Un commit per task, con `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Niente push senza richiesta.

## Prima di iniziare

Sul Mac non c'è nessun runtime iOS, quindi i test non partono. Lo scaricamento pesa diversi GB: va chiesto a Matteo.

```sh
xcodebuild -downloadPlatform iOS
xcrun simctl list devicetypes | grep iPhone          # scegli un tipo supportato dal runtime
xcrun simctl create "Sbu Binder Test" "<device type>" "<runtime>"
export DEST='platform=iOS Simulator,name=Sbu Binder Test'
```

A lavoro finito si cancella il simulatore: `xcrun simctl delete "Sbu Binder Test"`.

Comando dei test, da `Apps/SbuBinder`, chiamato **TEST** nei task:

```sh
xcodegen generate && xcodebuild test -project SbuBinder.xcodeproj -scheme SbuBinder -destination "$DEST" -quiet
```

## File

| File (sotto `Apps/SbuBinder/SbuBinder/`) | Responsabilità | Task |
|---|---|---|
| `Catalog/SaleCard.swift` | dati di vendita di una carta | 2 |
| `Model/CardCondition.swift` | scala delle condizioni | 3 |
| `Model/BinderSchemaV1.swift`, `BinderSchemaV2.swift`, `BinderMigrationPlan.swift` | schemi e migrazione | 3 |
| `Model/StoreBackup.swift` | copia del database prima della migrazione | 3 |
| `Views/StoreErrorScreen.swift` | cosa si vede se il database non si apre | 3 |
| `Sale/Holding.swift`, `Spares.swift`, `SaleLine.swift`, `SaleDraft.swift` | doppioni e prezzi | 4 |
| `Sale/CSVLine.swift`, `ExportFile.swift`, `CardmarketExport.swift`, `ExportFolder.swift` | dal prezzo al file | 4 |
| `Sale/PriceText.swift`, `RarityPrices.swift` | prezzi scritti a mano e ricordati | 5 |
| `Sale/ExportScreen.swift`, `PricesScreen.swift`, `FilesScreen.swift` | i tre passi | 5 |

`Model/CardCollection.swift` si elimina nel task 3.

---

### Task 1: prova su Cardmarket e CardNexus (Matteo)

Non blocca i task 2-5: finché manca l'esito, `CardmarketExport.repeatedNames` resta `.byHand`, la scelta sicura.

I file sono in `/Users/matteo/Downloads/sbu-binder-prova/`. Ogni riga costa 999 € e ha un commento "PROVA": se una finisse online per errore, nessuno la comprerebbe.

- [ ] **Step 1:** installa [cardmarket-bulk-import](https://chromewebstore.google.com/detail/cardmarket-bulk-import/lbjpmgmfhmgaenclkmfjfompieopaimb) e apri su Cardmarket la vendita in blocco di Lorcana, espansione Shimmering Skies.
- [ ] **Step 2:** carica `cardmarket-A-con-versione.csv` e compila. **Non pubblicare.** Per ogni riga guarda se il commento coincide con la carta: "Enchanted V2" deve stare sulla Enchanted.
- [ ] **Step 3:** ricarica la pagina e ripeti con `cardmarket-B-senza-versione.csv`.
- [ ] **Step 4:** l'espansione occupa più pagine da 100. Con una pagina che **non** contiene Prince Naveen, carica di nuovo il file A: la sua riga deve restare non abbinata, non finire su un'altra carta.
- [ ] **Step 5:** su CardNexus importa `cardnexus.csv` nell'inventario, non in vendita. Associa "Cardmarket ID" a Vendor ID, tipo Cardmarket. Annota se accetta Lorcana, l'italiano e le finiture Normal e Foil, poi cancella le tre righe.

**Esito.** Se negli step 2 e 4 ogni riga è giusta, `repeatedNames` diventa `.withVersion` (task 4, step 5). Se lo step 4 abbina una carta sbagliata, ci si ferma: i file vanno divisi per pagina e la spec va rivista.

I nomi simili vanno a mano qualunque sia l'esito: sono le carte il cui nome ha ogni parola contenuta in una parola del nome di un'altra carta dell'espansione ("Lantern" e "Rose Lantern"), più tre carte V.2 scambiate per la loro V.1 anche con la versione. La regola è stata confrontata con il motore di ricerca dell'estensione (fuse.js 7.5.0, estensione 1.4.4) in 2,2 milioni di ricerche su pagine a caso: 16 nomi unici sbagliati, gli stessi che trova la regola.

---

### Task 2: dati di vendita nel catalogo

**Files:**
- Modify: `Tools/cards/build_lorcana.py`
- Create: `Apps/SbuBinder/SbuBinder/Catalog/SaleCard.swift`
- Modify: `Apps/SbuBinder/SbuBinder/Catalog/CardCatalog.swift`, `Apps/SbuBinder/SbuBinder/App/Library.swift`
- Test: `Apps/SbuBinder/SbuBinderTests/Catalog/SaleCardTests.swift`

**Interfaces:**
- Produces: `SaleCard` (campi nel codice sotto); `CardCatalog.saleCard(id: String) -> SaleCard?`; `Library.finishIDs(of cardID: String) -> [String]`; `Library.copy(_ cardID: String, language: String, finish: String) -> CopyKey`.

- [ ] **Step 1: scrivi il test**

```swift
import Testing
@testable import SbuBinder

/// Runs against the real catalog: rebuild it with Tools/cards/build_lorcana.py after changing the script.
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

    @Test func everyCardHasAFinish() {
        let without = catalog.setCodes().keys.filter { catalog.saleCard(id: $0)?.finishes.isEmpty != false }
        #expect(without.isEmpty, "\(without.prefix(10))")
    }
}
```

- [ ] **Step 2: lancia TEST con `-only-testing:SbuBinderTests/SaleCardTests`.** Atteso: non compila, `saleCard` non esiste.

- [ ] **Step 3: aggiungi la tabella allo script.** Dopo `LINE = …`:

```python
CARDMARKET = re.compile(r"^https://www\.cardmarket\.com/en/Lorcana/Products/Singles/([^/]+)/[^/]+?(?:-V(\d+))?$")
```

Dopo `line_key`:

```python
def sale_row(card: dict) -> tuple:
    """(finishes, Cardmarket id, url, expansion, version) from a LorcanaJSON record."""
    links = card.get("externalLinks") or {}
    url = (links.get("cardmarketUrl") or "").split("?")[0] or None
    match = CARDMARKET.match(url or "")
    types = card.get("foilTypes") or []
    finishes = [name for name, held in (
        ("normal", not types or "None" in types),
        ("foil", not types or any(kind != "None" for kind in types)),
    ) if held]
    return (",".join(finishes), links.get("cardmarketId"), url,
            match[1] if match else None, int(match[2]) if match and match[2] else None)
```

In fondo a `executescript`, dopo `card_set`:

```sql
        CREATE TABLE card_sale(
            card_id INTEGER PRIMARY KEY REFERENCES card(id), name TEXT NOT NULL, finishes TEXT NOT NULL,
            cardmarket_id INTEGER, cardmarket_url TEXT, expansion TEXT, version INTEGER,
            is_repeated INTEGER NOT NULL DEFAULT 0);
```

Nel ciclo delle carte, subito dopo l'`INSERT INTO card`:

```python
        finishes, cardmarket_id, url, expansion, version = sale_row(base)
        db.execute("INSERT INTO card_sale VALUES (?, ?, ?, ?, ?, ?, ?, 0)",
                   (card_id, base["fullName"], finishes, cardmarket_id, url, expansion, version))
```

Dopo il controllo `if missing_prints:`:

```python
    # Shops find a card by name inside an expansion: these names alone are not enough.
    db.execute("""
        UPDATE card_sale SET is_repeated = 1 WHERE expansion IS NOT NULL AND (version IS NOT NULL OR (expansion, name) IN
            (SELECT expansion, name FROM card_sale GROUP BY expansion, name HAVING count(*) > 1))""")
```

In `self_check`:

```python
    link = "https://www.cardmarket.com/en/Lorcana/Products/Singles/The-First-Chapter/"
    assert sale_row({"foilTypes": ["Magma"], "externalLinks": {"cardmarketId": 9, "cardmarketUrl": link + "Hades-V2?language=1"}}) \
        == ("foil", 9, link + "Hades-V2", "The-First-Chapter", 2)
    assert sale_row({"foilTypes": ["None", "Silver"]}) == ("normal,foil", None, None, None, None)
    assert sale_row({"foilTypes": ["None"]})[0] == "normal"
```

Nella docstring, sotto `card_set`: `card_sale(card_id, name, finishes, cardmarket_id, cardmarket_url, expansion, version, is_repeated)`.

- [ ] **Step 4: ricostruisci il catalogo:** `python3 Tools/cards/build_lorcana.py`. Scarica i dati nuovi se LorcanaJSON li ha aggiornati. Poi controlla:

```sh
sqlite3 Apps/SbuBinder/SbuBinder/Packs/Lorcana/lorcana.sqlite \
  "SELECT count(*), sum(is_repeated), sum(finishes = 'foil'), sum(expansion IS NULL) FROM card_sale"
```

Con i dati dell'8/11/2026: `3556|809|570|2`. Con dati più nuovi i numeri crescono di poco.

- [ ] **Step 5: crea `Catalog/SaleCard.swift`**

```swift
import Foundation

/// What the shops know about a catalog card.
nonisolated struct SaleCard: Sendable, Hashable {
    let id: String
    /// The full English name, the one shops match on: "Elsa - The Fifth Spirit".
    let name: String
    let rarity: String
    /// The finishes the card was printed in, by the pack's ids.
    let finishes: [String]
    let cardmarketID: Int?
    let cardmarketURL: URL?
    /// Cardmarket's own expansion, like `Shimmering-Skies`: promos are filed apart from their set.
    let expansion: String?
    /// The number Cardmarket tells cards of one name apart with: 2 for "V.2".
    let version: Int?
    /// Whether the expansion has another card of this name, usually the Enchanted print.
    let isNameRepeated: Bool
}
```

- [ ] **Step 6: leggi la riga in `CardCatalog`**, dopo `cards(inSet:)`:

```swift
    /// What the shops know about a card; `nil` for a card, or a catalog, without sale data.
    func saleCard(id: String) -> SaleCard? {
        guard let number = Int(id) else { return nil }
        let sql = """
            SELECT s.name, c.rarity, s.finishes, s.cardmarket_id, s.cardmarket_url, s.expansion, s.version, s.is_repeated
            FROM card_sale s JOIN card c ON c.id = s.card_id WHERE s.card_id = ?
            """
        return (try? reader.rows(sql, [.integer(number)]) { row in
            SaleCard(
                id: id,
                name: row.text(0) ?? "",
                rarity: row.text(1) ?? "",
                finishes: (row.text(2) ?? "").split(separator: ",").map(String.init),
                cardmarketID: row.text(3).flatMap { Int($0) },
                cardmarketURL: row.text(4).flatMap { URL(string: $0) },
                expansion: row.text(5),
                version: row.text(6).flatMap { Int($0) },
                isNameRepeated: row.integer(7) != 0
            )
        })?.first
    }
```

- [ ] **Step 7: aggiungi a `Library`**, dopo `card(_:)`:

```swift
    /// The finishes a card was printed in, by id; all the pack's when the catalog does not say.
    func finishIDs(of cardID: String) -> [String] {
        catalog?.saleCard(id: cardID)?.finishes ?? pack.finishes.map(\.id)
    }

    /// A copy of the card in `finish`, or in the one finish it exists in: an Enchanted is always foil.
    func copy(_ cardID: String, language: String, finish: String) -> CopyKey {
        let printed = finishIDs(of: cardID)
        return CopyKey(game: pack.id, cardID: cardID, language: language,
                       finish: printed.contains(finish) ? finish : printed.first ?? finish)
    }
```

- [ ] **Step 8: lancia TEST per intero.** Atteso: passa, compresi i test del catalogo che c'erano già.
- [ ] **Step 9: commit** di script, sorgenti e test: `Sbu Binder: Cardmarket names, ids and printed finishes in the catalog`. Il file `.sqlite` resta ignorato da git.

---

### Task 3: una collezione sola

**Files:**
- Create: `Model/CardCondition.swift`, `Model/BinderSchemaV2.swift`, `Model/StoreBackup.swift`, `Views/StoreErrorScreen.swift`
- Rewrite: `Model/BinderSchemaV1.swift`, `Model/BinderMigrationPlan.swift`, `Model/CollectionEntry.swift`, `Model/CopyKey.swift`, `Model/CollectionStore.swift`, `Model/ModelContainer+Binder.swift`, `Model/ModelContainer+Preview.swift`, `Model/SampleCollection.swift`, `Collections/BinderHome.swift`
- Modify: `SbuBinderApp.swift`, `RootView.swift`, `App/Library.swift`, `Card/CardDetailScreen.swift`, `Collections/SetScreen.swift`, `Search/CatalogSearchSheet.swift`, `Scan/ScanModel.swift`, le anteprime in `Scan/`
- Delete: `Model/CardCollection.swift`
- Test: `SbuBinderTests/Model/MigrationTests.swift`, `CollectionStoreTests.swift` (riscritto), `SbuBinderUITests/BinderFlowTests.swift`
- Fixture già nel repo: `SbuBinderTests/Fixtures/binder-1.0.store`, scritto dal codice della 1.0. Due collezioni: carta 1 normale 2 + 3 copie, carta 1 foil 1, carta 2 normale 1.

**Interfaces:**
- Consumes: `Library.finishIDs(of:)`, `Library.copy(_:language:finish:)`.
- Produces: `CardCondition`; `CollectionEntry(_ copy: CopyKey, quantity: Int)` con `condition: String`, `price: Decimal?`; `CopyKey.condition` (predefinita `.nearMint`); `CollectionStore.add(_:quantity:)`, `entry(_:)`, `remove(oneOf:)`, `setQuantity(_:of:)`, `correctFinishes(_:)`; `Library.ownedCards(_ entries: [CollectionEntry]) -> [OwnedCard]`; `ModelContainer.binder(inMemory:url:)`.

- [ ] **Step 1: scrivi `MigrationTests.swift`**

```swift
import Foundation
import SwiftData
import Testing
@testable import SbuBinder

@MainActor
struct MigrationTests {
    /// A copy of the store written by 1.0, in a folder of its own.
    private func oldStore() throws -> URL {
        let fixture = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appending(path: "Fixtures/binder-1.0.store")
        let folder = URL.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let store = folder.appending(path: "binder.store")
        try FileManager.default.copyItem(at: fixture, to: store)
        return store
    }

    @Test func everyCopyOfEveryCollectionIsKept() throws {
        let container = try ModelContainer.binder(url: oldStore())
        let entries = try container.mainContext.fetch(FetchDescriptor<CollectionEntry>())
        #expect(entries.reduce(0) { $0 + $1.quantity } == 7)
        #expect(entries.count == 3)
        #expect(entries.first { $0.cardID == "1" && $0.finish == "normal" }?.quantity == 5)
        #expect(entries.allSatisfy { $0.condition == "NM" && $0.price == nil })
    }

    @Test func theOldStoreIsCopiedOnceBeforeTheMigration() throws {
        let store = try oldStore()
        let before = try Data(contentsOf: store)
        _ = try ModelContainer.binder(url: store)
        _ = try ModelContainer.binder(url: store)
        #expect(try Data(contentsOf: StoreBackup.folder(for: store).appending(path: "binder.store")) == before)
    }

    @Test func theModelWorksWithCloudKit() throws {
        let schema = Schema(versionedSchema: BinderSchemaV2.self)
        let url = URL.temporaryDirectory.appending(path: "cloud-\(UUID().uuidString).store")
        let configuration = ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .private("iCloud.dev.sbu.binder"))
        _ = try ModelContainer(for: schema, configurations: configuration)
    }
}
```

- [ ] **Step 2: riscrivi `CollectionStoreTests.swift`**

```swift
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
```

- [ ] **Step 3: lancia TEST.** Atteso: non compila.
- [ ] **Step 4: scrivi il modello.** Elimina `CardCollection.swift`, poi:

`Model/CardCondition.swift`

```swift
/// How worn a copy is, on Cardmarket's scale, best first. Stored in collection entries by raw value.
nonisolated enum CardCondition: String, Sendable, CaseIterable, Comparable {
    case mint = "MT"
    case nearMint = "NM"
    case excellent = "EX"
    case good = "GD"
    case lightPlayed = "LP"
    case played = "PL"
    case poor = "PO"

    /// The name every shop uses, never translated.
    var name: String {
        switch self {
        case .mint: "Mint"
        case .nearMint: "Near Mint"
        case .excellent: "Excellent"
        case .good: "Good"
        case .lightPlayed: "Light Played"
        case .played: "Played"
        case .poor: "Poor"
        }
    }

    /// Better is smaller, so sorting puts the best copy first.
    static func < (left: CardCondition, right: CardCondition) -> Bool {
        (allCases.firstIndex(of: left) ?? 0) < (allCases.firstIndex(of: right) ?? 0)
    }
}
```

`Model/CopyKey.swift`

```swift
/// Which copy a scan or a manual add means: the card, its finish, the language it is printed in and its condition.
nonisolated struct CopyKey: Sendable, Hashable {
    let game: String
    let cardID: String
    let language: String
    let finish: String
    var condition = CardCondition.nearMint
}
```

`Model/CollectionEntry.swift`

```swift
import Foundation
import SwiftData

/// How many copies of one card you own in one finish, language and condition. All the entries together
/// are the collection.
///
/// Knows nothing of any game: `game` is a pack's id, `cardID` the code of the card in that pack's
/// catalog, `finish` one of the pack's finishes.
@Model
final class CollectionEntry {
    var game: String = ""
    var cardID: String = ""
    /// Lowercased ISO 639-1 code of the printed copy, like `it`.
    var language: String = ""
    var finish: String = ""
    /// A `CardCondition` raw value.
    var condition: String = "NM"
    var quantity: Int = 0
    /// Your price for one copy, in euro; `nil` when the rarity's price applies.
    var price: Decimal?
    /// When a copy was last added, so the latest come first.
    var updatedAt: Date = Date.now

    init(_ copy: CopyKey, quantity: Int) {
        game = copy.game
        cardID = copy.cardID
        language = copy.language
        finish = copy.finish
        condition = copy.condition.rawValue
        self.quantity = quantity
    }
}
```

`Model/BinderSchemaV1.swift`

```swift
import Foundation
import SwiftData

/// The store as shipped in 1.0: several named collections. Frozen: only the migration reads it.
nonisolated enum BinderSchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)
    static var models: [any PersistentModel.Type] { [CardCollection.self, CollectionEntry.self] }

    @Model
    final class CardCollection {
        var name: String = ""
        var createdAt: Date = Date.now
        @Relationship(deleteRule: .cascade, inverse: \CollectionEntry.collection)
        var entries: [CollectionEntry]? = []

        init(name: String) {
            self.name = name
        }
    }

    @Model
    final class CollectionEntry {
        var game: String = ""
        var cardID: String = ""
        var language: String = ""
        var finish: String = ""
        var quantity: Int = 0
        var updatedAt: Date = Date.now
        var collection: CardCollection?

        init(game: String, cardID: String, language: String, finish: String, quantity: Int, collection: CardCollection) {
            self.game = game
            self.cardID = cardID
            self.language = language
            self.finish = finish
            self.quantity = quantity
            self.collection = collection
        }
    }
}
```

`Model/BinderSchemaV2.swift`

```swift
import SwiftData

/// One collection: every entry is in it, and each has a condition and a price of its own.
nonisolated enum BinderSchemaV2: VersionedSchema {
    static let versionIdentifier = Schema.Version(2, 0, 0)
    static var models: [any PersistentModel.Type] { [CollectionEntry.self] }
}
```

`Model/BinderMigrationPlan.swift`

```swift
import Foundation
import SwiftData

/// Every shipped schema, oldest first; add a stage with each new version.
nonisolated enum BinderMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [BinderSchemaV1.self, BinderSchemaV2.self] }
    static var stages: [MigrationStage] { [toOneCollection] }

    /// The collections become one: entries for the same copy add up, so no copy is lost.
    private static let toOneCollection = MigrationStage.custom(
        fromVersion: BinderSchemaV1.self,
        toVersion: BinderSchemaV2.self,
        willMigrate: { context in
            let newestFirst = [SortDescriptor(\BinderSchemaV1.CollectionEntry.updatedAt, order: .reverse)]
            var kept: [[String]: BinderSchemaV1.CollectionEntry] = [:]
            for entry in try context.fetch(FetchDescriptor(sortBy: newestFirst)) {
                let copy = [entry.game, entry.cardID, entry.language, entry.finish]
                if let first = kept[copy] {
                    first.quantity += entry.quantity
                    context.delete(entry)
                } else {
                    kept[copy] = entry
                }
            }
            try context.save()
        },
        didMigrate: nil
    )
}
```

`Model/StoreBackup.swift`

```swift
import Foundation

/// A copy of the store as it was before this version first opened it, in case the migration goes wrong.
nonisolated enum StoreBackup {
    /// Where the copy of `store` goes: a folder beside it.
    static func folder(for store: URL) -> URL {
        store.deletingLastPathComponent().appending(path: "Prima della 2.0", directoryHint: .isDirectory)
    }

    /// Copies the store and its journal, unless a copy is already there: only the first one predates the migration.
    static func copyOnce(_ store: URL) throws {
        let files = FileManager.default
        let folder = folder(for: store)
        guard files.fileExists(atPath: store.path(percentEncoded: false)),
              !files.fileExists(atPath: folder.path(percentEncoded: false)) else { return }
        // Copied under another name first: a folder left half full must not pass for a good copy.
        let partial = folder.appendingPathExtension("parziale")
        try? files.removeItem(at: partial)
        try files.createDirectory(at: partial, withIntermediateDirectories: true)
        for suffix in ["", "-wal", "-shm"] {
            let source = store.deletingLastPathComponent().appending(path: store.lastPathComponent + suffix)
            guard files.fileExists(atPath: source.path(percentEncoded: false)) else { continue }
            try files.copyItem(at: source, to: partial.appending(path: source.lastPathComponent))
        }
        try files.moveItem(at: partial, to: folder)
    }
}
```

`Model/ModelContainer+Binder.swift`

```swift
import Foundation
import SwiftData

extension ModelContainer {
    /// The collection, in Application Support, on this iPhone only. Kept apart from the catalogs, which
    /// are read-only files in the bundle. The model follows CloudKit's rules, so opt-in iCloud sync
    /// (ADR-0008) needs no migration later.
    /// - Parameter url: Another place for the store, for the migration tests.
    static func binder(inMemory: Bool = false, url: URL? = nil) throws -> ModelContainer {
        let schema = Schema(versionedSchema: BinderSchemaV2.self)
        let configuration = if let url {
            ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
        } else {
            ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory, cloudKitDatabase: .none)
        }
        if !inMemory { try StoreBackup.copyOnce(configuration.url) }
        return try ModelContainer(for: schema, migrationPlan: BinderMigrationPlan.self, configurations: configuration)
    }
}
```

`Model/CollectionStore.swift`

```swift
import Foundation
import SwiftData

/// Adds and removes copies in the collection, and takes back the last add.
@MainActor
struct CollectionStore {
    let context: ModelContext

    /// More copies of this kind; the entry they went into, to undo it.
    @discardableResult
    func add(_ copy: CopyKey, quantity: Int = 1) -> CollectionEntry {
        if let entry = entry(copy) {
            entry.quantity += quantity
            entry.updatedAt = .now
            save()
            return entry
        }
        let new = CollectionEntry(copy, quantity: quantity)
        context.insert(new)
        save()
        return new
    }

    /// Where the collection keeps this copy, if it holds one.
    func entry(_ copy: CopyKey) -> CollectionEntry? {
        let (game, cardID, language, finish, condition) = (copy.game, copy.cardID, copy.language, copy.finish, copy.condition.rawValue)
        let same = #Predicate<CollectionEntry> {
            $0.game == game && $0.cardID == cardID && $0.language == language && $0.finish == finish && $0.condition == condition
        }
        return try? context.fetch(FetchDescriptor(predicate: same)).first
    }

    /// One copy fewer; the entry goes when none are left.
    func remove(oneOf entry: CollectionEntry) {
        setQuantity(entry.quantity - 1, of: entry)
    }

    func setQuantity(_ quantity: Int, of entry: CollectionEntry) {
        if quantity <= 0 {
            context.delete(entry)
        } else {
            entry.quantity = quantity
        }
        save()
    }

    /// Moves copies saved in a finish their card was never printed in, like a "normal" Enchanted, to the one it has.
    /// - Parameter finishes: The finishes a card exists in, by card id.
    func correctFinishes(_ finishes: (String) -> [String]) {
        for entry in (try? context.fetch(FetchDescriptor<CollectionEntry>())) ?? [] {
            let printed = finishes(entry.cardID)
            guard let right = printed.first, !printed.contains(entry.finish) else { continue }
            let copy = CopyKey(game: entry.game, cardID: entry.cardID, language: entry.language, finish: right,
                               condition: CardCondition(rawValue: entry.condition) ?? .nearMint)
            if let other = self.entry(copy) {
                other.quantity += entry.quantity
                if other.price == nil { other.price = entry.price }
                context.delete(entry)
            } else {
                entry.finish = right
            }
        }
        save()
    }

    private func save() {
        // A failed save leaves the change in the context, where autosave retries it.
        try? context.save()
    }
}
```

`Model/SampleCollection.swift`: togli l'estensione di `CardCollection` e cambia `fill`:

```swift
    @MainActor
    static func fill(_ context: ModelContext) {
        let store = CollectionStore(context: context)
        for (index, id) in cardIDs.enumerated() {
            store.add(CopyKey(game: GamePack.lorcana.id, cardID: id, language: index.isMultiple(of: 3) ? "en" : "it",
                              finish: index.isMultiple(of: 4) ? "foil" : "normal"), quantity: 1 + index % 2)
        }
    }
```

`Model/ModelContainer+Preview.swift`: il corpo diventa `let container = try! ModelContainer.binder(inMemory: true)`, `SampleCollection.fill(container.mainContext)`, `return container`.

- [ ] **Step 5: l'app si apre anche quando il database non si apre.** `SbuBinderApp.swift`:

```swift
@main
struct SbuBinderApp: App {
    /// `nil` when the store cannot be opened: the app says so and leaves the file alone.
    private let container: ModelContainer?
    @State private var library = Library()

    init() {
        let isMadeUp = LaunchMode.isDemo || LaunchMode.isEmpty
        container = try? .binder(inMemory: isMadeUp)
        if LaunchMode.isDemo, let container { SampleCollection.fill(container.mainContext) }
    }

    var body: some Scene {
        WindowGroup {
            if let container {
                RootView()
                    .environment(library)
                    .modelContainer(container)
            } else {
                StoreErrorScreen()
            }
        }
    }
}
```

`Views/StoreErrorScreen.swift`:

```swift
import SbuKit
import SwiftUI

/// Shown instead of an empty binder when the collection cannot be opened: nothing was deleted.
struct StoreErrorScreen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space4) {
            Text("Non riesco ad aprire la tua collezione")
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
            Text("Le carte sono ancora su questo iPhone. Non eliminare l'app: chiudila e riaprila, oppure installa l'aggiornamento più recente.")
        }
        .foregroundStyle(SbuTheme.ink)
        .padding(SbuTheme.space4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(SbuTheme.paper)
    }
}

#Preview("Light") { StoreErrorScreen() }
#Preview("Dark") { StoreErrorScreen().preferredColorScheme(.dark) }
```

`RootView.swift`: aggiungi `@Environment(\.modelContext) private var context` e cambia il task:

```swift
        .task {
            await library.load()
            CollectionStore(context: context).correctFinishes(library.finishIDs)
        }
```

- [ ] **Step 6: togli il parametro `collection` dalle schermate.**

`App/Library.swift`:

```swift
    /// The collection's cards of this pack, each with every copy counted, whatever finish, language or condition.
    func ownedCards(_ entries: [CollectionEntry]) -> [OwnedCard] {
        let normal = pack.finishes.first?.id
        return Dictionary(grouping: entries.filter { $0.game == pack.id }, by: \.cardID).map { id, copies in
            OwnedCard(
                cardID: id,
                setCode: setOfCard[id] ?? "",
                number: card(id)?.number ?? 0,
                copies: copies.reduce(0) { $0 + $1.quantity },
                hasFoil: copies.contains { $0.finish != normal }
            )
        }
    }
```

`Card/CardDetailScreen.swift`: `import SwiftData` c'è già. Sostituisci `let collection` e `copies`:

```swift
    let cardID: String
    @Query private var held: [CollectionEntry]

    init(cardID: String) {
        self.cardID = cardID
        _held = Query(filter: #Predicate<CollectionEntry> { $0.cardID == cardID })
    }

    private var copies: [CollectionEntry] {
        held.filter { $0.game == library.pack.id }
    }
```

Il `ForEach` degli stepper diventa `ForEach(library.pack.finishes.filter { library.finishIDs(of: cardID).contains($0.id) })`. In `setQuantity` il ramo `else if` diventa:

```swift
        } else if value > 0 {
            store.add(CopyKey(game: library.pack.id, cardID: cardID, language: language, finish: finish), quantity: value)
        }
```

`Collections/SetScreen.swift`: `import SwiftData`; al posto di `let collection` metti `@Query private var entries: [CollectionEntry]` e, per non cambiare l'inizializzatore, dichiaralo `private`; usa `library.ownedCards(entries)` e `CardDetailScreen(cardID: card.id)`. Aggiungi l'init esplicito, perché la proprietà privata rende privato quello automatico:

```swift
    init(set: CardSet) {
        self.set = set
    }
```

`Search/CatalogSearchSheet.swift`: al posto di `let collection` metti `@Query private var entries: [CollectionEntry]` e `init() {}`. Le righe cambiate:

```swift
                            count: store.entry(copy(card))?.quantity ?? 0,
                            total: entries.filter { $0.game == library.pack.id && $0.cardID == card.id }.reduce(0) { $0 + $1.quantity },
```

```swift
    private func copy(_ card: CatalogCard) -> CopyKey {
        library.copy(card.id, language: language, finish: finish)
    }

    private func add(_ card: CatalogCard) {
        store.add(copy(card))
        added += 1
    }

    private func remove(_ card: CatalogCard) {
        guard let entry = store.entry(copy(card)) else { return }
        store.remove(oneOf: entry)
        added += 1
    }
```

`Scan/ScanModel.swift`: togli la proprietà e il parametro `collection`. Poi:

```swift
    /// Saves the proposed card, or the one picked among several.
    func confirm(_ cardID: String) {
        guard let proposal else { return }
        save(library.copy(cardID, language: proposal.language, finish: proposal.finish))
        self.proposal = nil
        proposer = FrameVoter(framesNeeded: 2)
    }

    /// One copy of this kind fewer, in the collection and in the session.
    func removeOne(_ copy: CopyKey) {
        if let entry = store.entry(copy) { store.remove(oneOf: entry) }
        log.removeOne(copy)
    }

    /// The last copy saved was foil after all, or was not: it moves to the other finish, if the card has one.
    func switchLastFinish() {
        guard let lastSaved else { return }
        let switched = library.copy(lastSaved.cardID, language: lastSaved.language, finish: finish(foil: !isFoil(lastSaved.finish)))
        guard switched != lastSaved else { return }
        if let entry = store.entry(lastSaved) { store.remove(oneOf: entry) }
        store.add(switched)
        log.replaceLatest(with: switched)
    }

    private func save(_ copy: CopyKey) {
        store.add(copy)
        log.add(copy)
        flight = Flight(number: (flight?.number ?? 0) + 1, cardID: copy.cardID)
    }
```

In `handle` la riga del burst diventa `if let id = voter.add(vote) { save(library.copy(id, language: language, finish: finish)) }`.

Nelle anteprime di `ScanTray`, `ScannerScreen` e `LastSavedRow` togli `collection: .preview, `; in quelle di `CardDetailScreen`, `SetScreen` e `CatalogSearchSheet` togli l'argomento `collection`.

- [ ] **Step 7: riscrivi `BinderHome.swift`** (anteprime invariate in fondo al file; `setSection` resta com'è, tranne il nome della funzione chiamante):

```swift
import SbuKit
import SwiftData
import SwiftUI

/// The tool screen: your collection as a binder, its cards in a grid by set, and Scansiona always
/// under the thumb.
struct BinderHome: View {
    @Environment(Library.self) private var library
    @Environment(\.modelContext) private var context
    @Query private var entries: [CollectionEntry]
    @State private var isScanning = false
    @State private var isSearching = false
    @State private var openedCard: String?
    @State private var openedSet: CardSet?

    var body: some View {
        ScrollView { content }
            .sbuPaper(grid: entries.isEmpty)
            .safeAreaInset(edge: .bottom) { actions }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Cerca una carta", systemImage: "magnifyingglass") { isSearching = true }
                        .accessibilityIdentifier("search")
                }
            }
            .navigationDestination(item: $openedCard) { CardDetailScreen(cardID: $0) }
            .navigationDestination(item: $openedSet) { SetScreen(set: $0) }
            .fullScreenCover(isPresented: $isScanning) {
                ScannerScreen(model: ScanModel(library: library, store: CollectionStore(context: context)))
            }
            .sheet(isPresented: $isSearching) { CatalogSearchSheet() }
    }

    private var content: some View {
        let owned = library.ownedCards(entries)
        let copies = entries.reduce(0) { $0 + $1.quantity }
        return VStack(alignment: .leading, spacing: SbuTheme.space8) {
            VStack(alignment: .leading, spacing: SbuTheme.space6) {
                SbuScreenTitle("La mia collezione", cartiglio: String(localized: "Sbu · Binder · \(library.pack.name)"))
                if owned.isEmpty {
                    SbuEmpty(sentence: "Inquadra la prima carta: Sbu Binder legge la riga in basso e la mette qui.")
                } else {
                    SbuFigure(
                        value: copies.formatted(),
                        context: Text("\(owned.count) carte diverse"),
                        accessibilityLabel: Text("\(copies) copie, \(owned.count) carte diverse")
                    )
                }
            }
            ForEach(OwnedCard.sections(owned, sets: library.sets), id: \.set.code) { section in
                setSection(section.set, cards: section.cards)
            }
        }
        .padding(.horizontal, SbuTheme.space4)
        .padding(.bottom, SbuTheme.space6)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Always under the thumb, over the grid's last row.
    private var actions: some View {
        Button("Scansiona", systemImage: "camera.viewfinder") { isScanning = true }
            .buttonStyle(SbuButtonStyle(.primary))
            .accessibilityIdentifier("scan")
            .padding(.horizontal, SbuTheme.space4)
            .padding(.vertical, SbuTheme.space2)
            .background(SbuTheme.paper)
    }
```

Segue `setSection(_:cards:)`, copiata invariata dal file di oggi, e la graffa di chiusura.

- [ ] **Step 8: aggiorna il catalogo delle stringhe.** Da `Apps/SbuBinder/SbuBinder`:

```sh
python3 - <<'PY'
import json
path = "Localizable.xcstrings"
data = json.load(open(path))
for gone in ["Cambia, crea, rinomina o elimina una collezione", "Collezione", "Collezione: %@", "Crea", "Elimina la collezione",
             "Eliminare %@?", "Le carte salvate qui vengono cancellate da questo iPhone.", "Nome", "Nuova collezione",
             "Raccoglitore blu", "Rinomina", "Salva"]:
    data["strings"].pop(gone, None)
new = {
    "Non riesco ad aprire la tua collezione": "Unable to open your collection",
    "Le carte sono ancora su questo iPhone. Non eliminare l'app: chiudila e riaprila, oppure installa l'aggiornamento più recente.":
        "Your cards are still on this iPhone. Don't delete the app: close it and open it again, or install the latest update.",
}
for it, en in new.items():
    data["strings"][it] = {"localizations": {lang: {"stringUnit": {"state": "translated", "value": text}} for lang, text in (("en", en), ("it", it))}}
data["strings"] = dict(sorted(data["strings"].items()))
open(path, "w").write(json.dumps(data, ensure_ascii=False, indent=2, separators=(",", ": ")) + "\n")
PY
grep -rnE '"(Salva|Nome|Crea)"' --include='*.swift' . ; git diff --stat Localizable.xcstrings
```

Se `grep` trova ancora una chiave tolta, rimettila. Il diff deve toccare solo le chiavi elencate: se riscrive tutto il file, adegua rientri e separatori a quelli di oggi.

- [ ] **Step 9: aggiorna i test dell'interfaccia.** In `testFirstLaunchOpensAnEmptyBinderReadyToScan` tieni l'attesa di `scan`, aggiungi `XCTAssertTrue(app.staticTexts["La mia collezione"].exists)`, l'audit e lo scatto, e cancella tutto ciò che usa `collectionMenu`. In `XCUIApplication+Binder.swift` il commento di `.sample` diventa `/// The sample collection, and the demo camera.`
- [ ] **Step 10: lancia TEST**, poi lo schema `SbuBinderSnapshots` con `-only-testing:SbuBinderUITests/BinderFlowTests`. Atteso: tutto passa. `grep -rn 'CardCollection' SbuBinder` trova solo `BinderSchemaV1.swift` e la migrazione.
- [ ] **Step 11: commit:** `Sbu Binder: one collection, with a condition and a price on every entry`.

---

### Task 4: doppioni, prezzi e file CSV

**Files:**
- Create: `Sale/Holding.swift`, `Sale/Spares.swift`, `Sale/SaleLine.swift`, `Sale/SaleDraft.swift`, `Sale/CSVLine.swift`, `Sale/ExportFile.swift`, `Sale/CardmarketExport.swift`, `Sale/ExportFolder.swift`
- Test: `SbuBinderTests/Sale/SparesTests.swift`, `SbuBinderTests/Sale/CardmarketExportTests.swift`

**Interfaces:**
- Consumes: `SaleCard`, `CopyKey`, `CardCondition`, `CollectionEntry`.
- Produces: `Holding(copy:quantity:price:)`, `Holding(_ entry:)`; `Spares.of(_:keeping:plainFinish:language:) -> [Holding]`; `SaleDraft(_:prices:card:)` con `lines`, `copies`, `copiesWithoutPrice`, `unknownCopies`; `CardmarketExport(_:plainFinish:repeatedNames:)` con `files`, `byHand`; `ExportFolder.write(_:in:) throws -> [URL]`.

- [ ] **Step 1: scrivi `SparesTests.swift`**

```swift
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
```

- [ ] **Step 2: scrivi `CardmarketExportTests.swift`**

```swift
import Foundation
import Testing
@testable import SbuBinder

struct CardmarketExportTests {
    private func card(_ id: String, _ name: String, rarity: String, version: Int? = nil, repeated: Bool = false, expansion: String? = "The-First-Chapter") -> SaleCard {
        SaleCard(id: id, name: name, rarity: rarity, finishes: ["normal", "foil"], cardmarketID: 1, cardmarketURL: nil,
                 expansion: expansion, version: version, isNameRepeated: repeated)
    }

    private var cards: [String: SaleCard] {
        ["1": card("1", "Ariel - On Human Legs", rarity: "Uncommon"),
         "5": card("5", "Hades - King of Olympus", rarity: "Rare", version: 1, repeated: true),
         "205": card("205", "Hades - King of Olympus", rarity: "Enchanted", version: 2, repeated: true),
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
```

- [ ] **Step 3: lancia TEST.** Atteso: non compila.
- [ ] **Step 4: crea i tipi in `Sale/`.**

`Holding.swift`

```swift
import Foundation

/// An entry's values, free of the store: what duplicates and exports are worked out on.
nonisolated struct Holding: Sendable, Hashable {
    let copy: CopyKey
    var quantity: Int
    var price: Decimal?
}

extension Holding {
    @MainActor
    init(_ entry: CollectionEntry) {
        self.init(
            copy: CopyKey(game: entry.game, cardID: entry.cardID, language: entry.language, finish: entry.finish,
                          condition: CardCondition(rawValue: entry.condition) ?? .nearMint),
            quantity: entry.quantity,
            price: entry.price
        )
    }
}
```

`Spares.swift`

```swift
/// The copies beyond the ones you keep of each card, whatever finish, language or condition they are in.
nonisolated enum Spares {
    /// - Parameters:
    ///   - keeping: How many copies of each card stay.
    ///   - plainFinish: The pack's ordinary finish; any other is kept first.
    ///   - language: Copies in this language are kept before the others.
    static func of(_ holdings: [Holding], keeping: Int, plainFinish: String, language: String) -> [Holding] {
        Dictionary(grouping: holdings, by: \.copy.cardID).sorted { $0.key < $1.key }.flatMap { _, held -> [Holding] in
            var toKeep = keeping
            // Kept first: special finishes, then the best condition, then the app's language.
            return held.sorted { rank($0.copy, plainFinish, language) < rank($1.copy, plainFinish, language) }.compactMap { holding -> Holding? in
                let kept = min(toKeep, holding.quantity)
                toKeep -= kept
                guard holding.quantity > kept else { return nil }
                var spare = holding
                spare.quantity -= kept
                return spare
            }
        }
    }

    private static func rank(_ copy: CopyKey, _ plainFinish: String, _ language: String) -> (Int, CardCondition, Int, String) {
        (copy.finish == plainFinish ? 1 : 0, copy.condition, copy.language == language ? 0 : 1, copy.language)
    }
}
```

`SaleLine.swift`

```swift
import Foundation

/// Copies of one kind going out for sale, at one price.
nonisolated struct SaleLine: Sendable, Hashable {
    let card: SaleCard
    let language: String
    let finish: String
    let condition: CardCondition
    let quantity: Int
    /// Euro for one copy.
    let price: Decimal
}
```

`SaleDraft.swift`

```swift
import Foundation

/// What an export starts from: each holding matched to its card and its price.
nonisolated struct SaleDraft: Sendable, Hashable {
    private(set) var lines: [SaleLine] = []
    /// Copies left out because neither they nor their rarity has a price.
    private(set) var copiesWithoutPrice = 0
    /// Copies left out because the catalog no longer has their card.
    private(set) var unknownCopies = 0

    var copies: Int { lines.reduce(0) { $0 + $1.quantity } }

    /// - Parameters:
    ///   - prices: Euro for one copy, by rarity. A holding's own price wins.
    ///   - card: The catalog's sale data, by card id.
    init(_ holdings: [Holding], prices: [String: Decimal], card: (String) -> SaleCard?) {
        for holding in holdings {
            guard let card = card(holding.copy.cardID) else {
                unknownCopies += holding.quantity
                continue
            }
            guard let price = holding.price ?? prices[card.rarity], price > 0 else {
                copiesWithoutPrice += holding.quantity
                continue
            }
            lines.append(SaleLine(card: card, language: holding.copy.language, finish: holding.copy.finish,
                                  condition: holding.copy.condition, quantity: holding.quantity, price: price))
        }
    }
}
```

`CSVLine.swift`

```swift
/// One line of comma-separated text; fields with a comma, a quote or a line break are quoted.
nonisolated enum CSVLine {
    static func of(_ fields: [String]) -> String {
        fields.map { field in
            field.contains { ",\"\n\r".contains($0) } ? "\"" + field.replacing("\"", with: "\"\"") + "\"" : field
        }.joined(separator: ",")
    }
}
```

`ExportFile.swift`

```swift
/// One file of an export, before it is written.
nonisolated struct ExportFile: Sendable, Hashable, Identifiable {
    var id: String { name }
    let name: String
    let text: String
    let copies: Int
}
```

`CardmarketExport.swift`

```swift
import Foundation

/// The files for Cardmarket's bulk listing page, filled by the browser extension cardmarket-bulk-import.
///
/// The extension finds cards by name alone, on the page of one expansion, and leaves the foil box to you:
/// one file per expansion, with the foils apart.
nonisolated struct CardmarketExport: Sendable, Hashable {
    /// How cards that share their name with another of the expansion go out.
    enum RepeatedNames: Sendable { case withVersion, byHand }

    /// Set by the trial on a real account (docs/superpowers/plans/2026-12-19-sbu-binder-1-export-cardmarket.md, task 1).
    static let repeatedNames = RepeatedNames.byHand
    static let header = ["name", "quantity", "price", "language", "condition", "comment"]

    let files: [ExportFile]
    /// Cards no file can place safely: to list on Cardmarket one by one.
    let byHand: [SaleLine]

    init(_ lines: [SaleLine], plainFinish: String, repeatedNames: RepeatedNames = Self.repeatedNames) {
        var rows: [String: [(line: SaleLine, name: String)]] = [:]
        var byHand: [SaleLine] = []
        for line in lines {
            guard let expansion = line.card.expansion, let name = Self.name(of: line.card, repeatedNames) else {
                byHand.append(line)
                continue
            }
            rows[line.finish == plainFinish ? expansion : "\(expansion)-\(line.finish)", default: []].append((line, name))
        }
        self.byHand = byHand
        files = rows.sorted { $0.key < $1.key }.map { key, rows in
            let text = [Self.header] + rows.sorted { $0.name < $1.name }.map { row in
                // The extension reads a decimal comma as zero: Decimal's own description always has a point.
                [row.name, "\(row.line.quantity)", "\(row.line.price)", Self.language(row.line.language), row.line.condition.name, ""]
            }
            return ExportFile(name: "cardmarket-\(key).csv", text: text.map(CSVLine.of).joined(separator: "\n") + "\n",
                              copies: rows.reduce(0) { $0 + $1.line.quantity })
        }
    }

    /// The name on Cardmarket's page; `nil` when it could be taken for another card.
    private static func name(of card: SaleCard, _ repeatedNames: RepeatedNames) -> String? {
        guard card.isNameRepeated else { return card.name }
        guard repeatedNames == .withVersion, let version = card.version else { return nil }
        return "\(card.name) (V.\(version))"
    }

    /// "Italian" for `it`: Cardmarket's English names, which the extension knows.
    private static func language(_ code: String) -> String {
        Locale(identifier: "en").localizedString(forLanguageCode: code) ?? code
    }
}
```

`ExportFolder.swift`

```swift
import Foundation

/// Where an export's files wait to be shared: a fresh folder each time, so no old file goes along.
nonisolated enum ExportFolder {
    /// Writes every file or none.
    static func write(_ files: [ExportFile], in parent: URL = .temporaryDirectory) throws -> [URL] {
        let folder = parent.appending(path: "export", directoryHint: .isDirectory)
        try? FileManager.default.removeItem(at: folder)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        do {
            return try files.map { file in
                let url = folder.appending(path: file.name)
                try Data(file.text.utf8).write(to: url, options: .atomic)
                return url
            }
        } catch {
            try? FileManager.default.removeItem(at: folder)
            throw error
        }
    }
}
```

- [ ] **Step 5: se il task 1 è riuscito**, metti `repeatedNames = RepeatedNames.withVersion`. Altrimenti lascia `.byHand`.
- [ ] **Step 6: lancia TEST.** Atteso: passa.
- [ ] **Step 7: commit:** `Sbu Binder: spare copies, rarity prices and Cardmarket files`.

---

### Task 5: le schermate dell'export

**Files:**
- Create: `Sale/PriceText.swift`, `Sale/RarityPrices.swift`, `Sale/ExportScreen.swift`, `Sale/PricesScreen.swift`, `Sale/FilesScreen.swift`
- Modify: `Collections/BinderHome.swift`, `Localizable.xcstrings`
- Test: `SbuBinderTests/Sale/PriceTextTests.swift`, `SbuBinderUITests/BinderFlowTests.swift`, `SbuBinderUITests/XCUIApplication+Binder.swift`

**Interfaces:**
- Consumes: tutto ciò che producono i task 2-4.
- Produces: `ExportScreen()`, presentata da `BinderHome`.

- [ ] **Step 1: scrivi `PriceTextTests.swift`**

```swift
import Foundation
import Testing
@testable import SbuBinder

struct PriceTextTests {
    @Test(arguments: [("0,10", "0.1"), ("0.10", "0.1"), (" 12 ", "12"), ("8,5", "8.5")])
    func readsEitherDecimalMark(text: String, price: String) {
        #expect(PriceText.price(text) == Decimal(string: price))
    }

    @Test(arguments: ["", "abc", "0", "0,00", "-1", "1.2.3", "1,234", "1.000,50"])
    func refusesWhatIsNotAPrice(text: String) {
        #expect(PriceText.price(text) == nil)
    }

    @Test func rarityPricesAreRemembered() throws {
        let defaults = try #require(UserDefaults(suiteName: "RarityPrices-\(UUID().uuidString)"))
        RarityPrices.save(["Common": "0,10"], to: defaults)
        #expect(RarityPrices.load(from: defaults) == ["Common": "0,10"])
    }
}
```

- [ ] **Step 2: aggiungi il test del flusso** a `BinderFlowTests`. La collezione di esempio ha cinque doppioni: carte 2, 12 e 108 (The First Chapter), 468 (Into the Inklands) e 215, una Enchanted senza prezzo.

```swift
    @MainActor
    func testSparesBecomeCardmarketFiles() throws {
        let app = XCUIApplication.binder(.sample)
        app.element("export").tapWhenReady()
        XCTAssertTrue(app.element("exportSummary").waitForExistence(timeout: 5))
        XCTAssertTrue(app.element("exportSummary").label.contains("5"), app.element("exportSummary").label)
        try app.audit()
        shot(app, "9-export")

        app.element("continue").tapWhenReady()
        for (rarity, price) in [("Common", "0,10"), ("Uncommon", "0,20"), ("Super Rare", "2,50")] {
            let field = app.textFields["price-\(rarity)"]
            field.tapWhenReady()
            field.typeText(price)
        }
        XCTAssertTrue(app.element("withoutPrice").label.contains("1"), app.element("withoutPrice").label)
        try app.audit()
        shot(app, "10-prices")

        app.element("makeFiles").tapWhenReady()
        XCTAssertTrue(app.staticTexts["cardmarket-The-First-Chapter.csv"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["cardmarket-Into-the-Inklands.csv"].exists)
        XCTAssertTrue(app.element("shareFiles").isHittable)
        try app.audit()
        shot(app, "11-files")
    }
```

In `XCUIApplication.binder`, prima di `launch()`, perché i prezzi di una prova non passino alla successiva:

```swift
        app.launchArguments += ["-rarityPrices", "{}", "-copiesToKeep", "1"]
```

- [ ] **Step 3: lancia i due test.** Atteso: non compila.
- [ ] **Step 4: scrivi i prezzi.**

`Sale/PriceText.swift`

```swift
import Foundation

/// A price as typed, with a comma or a point.
nonisolated enum PriceText {
    /// Euro, above zero and with at most two decimals; `nil` for anything else, so a typo never becomes a price.
    static func price(_ text: String) -> Decimal? {
        let typed = text.trimmingCharacters(in: .whitespaces).replacing(",", with: ".")
        guard typed.wholeMatch(of: /\d{1,6}(\.\d{1,2})?/) != nil,
              let price = Decimal(string: typed, locale: Locale(identifier: "en_US_POSIX")), price > 0 else { return nil }
        return price
    }
}
```

`Sale/RarityPrices.swift`

```swift
import Foundation

/// The price for each rarity, as typed, kept for the next export.
nonisolated enum RarityPrices {
    /// The rarities one price can cover. Enchanted, Epic, Iconic and Special cards differ too much.
    static let rarities = ["Common", "Uncommon", "Rare", "Super Rare", "Legendary"]
    private static let key = "rarityPrices"

    static func load(from defaults: UserDefaults = .standard) -> [String: String] {
        defaults.dictionary(forKey: key) as? [String: String] ?? [:]
    }

    static func save(_ texts: [String: String], to defaults: UserDefaults = .standard) {
        defaults.set(texts, forKey: key)
    }
}
```

- [ ] **Step 5: scrivi le tre schermate.**

`Sale/ExportScreen.swift`

```swift
import SbuKit
import SwiftData
import SwiftUI

/// First step of an export: which copies go, and where.
struct ExportScreen: View {
    private enum Scope: Hashable { case spares, everything }

    @Environment(Library.self) private var library
    @Environment(\.dismiss) private var dismiss
    @Query private var entries: [CollectionEntry]
    @AppStorage("copiesToKeep") private var copiesToKeep = 1
    @State private var scope = Scope.spares

    init() {}

    var body: some View {
        let going = holdings
        let copies = going.reduce(0) { $0 + $1.quantity }
        NavigationStack {
            List {
                Section {
                    Picker("Che cosa", selection: $scope) {
                        Text("Doppioni").tag(Scope.spares)
                        Text("Tutto").tag(Scope.everything)
                    }
                    .pickerStyle(.segmented)
                    if scope == .spares {
                        Stepper(value: $copiesToKeep, in: 1...4) {
                            LabeledContent("Copie da tenere", value: copiesToKeep.formatted())
                        }
                        .accessibilityIdentifier("copiesToKeep")
                    }
                } header: {
                    Text("Che cosa")
                } footer: {
                    Text("\(copies) copie da esportare")
                        .accessibilityIdentifier("exportSummary")
                }
                Section {
                    Text("Cardmarket")
                } header: {
                    Text("Per dove")
                } footer: {
                    Text("Un file per espansione. Li carichi dal computer, con un'estensione del browser. Le carte restano nella collezione: le togli tu quando le hai vendute.")
                }
            }
            .scrollContentBackground(.hidden)
            .background(SbuTheme.paper)
            .navigationTitle("Esporta")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annulla") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                NavigationLink("Continua") { PricesScreen(holdings: going, close: { dismiss() }) }
                    .buttonStyle(SbuButtonStyle(.primary))
                    .disabled(copies == 0)
                    .accessibilityIdentifier("continue")
                    .padding(SbuTheme.space4)
                    .background(SbuTheme.paper)
            }
        }
    }

    private var holdings: [Holding] {
        let all = entries.filter { $0.game == library.pack.id }.map(Holding.init)
        guard scope == .spares else { return all }
        return Spares.of(all, keeping: copiesToKeep, plainFinish: library.pack.finishes.first?.id ?? "", language: library.defaultLanguage)
    }
}

#Preview("Light") {
    ExportScreen()
        .modelContainer(.preview)
        .environment(Library())
}

#Preview("Dark") {
    ExportScreen()
        .modelContainer(.preview)
        .environment(Library())
        .preferredColorScheme(.dark)
}
```

`Sale/PricesScreen.swift`

```swift
import SbuKit
import SwiftUI

/// Second step: a price for each rarity that is going out.
struct PricesScreen: View {
    let holdings: [Holding]
    let close: () -> Void
    @Environment(Library.self) private var library
    @State private var texts = RarityPrices.load()

    var body: some View {
        let draft = draft
        let counts = copiesByRarity
        List {
            Section {
                ForEach(RarityPrices.rarities.filter { counts[$0] != nil }, id: \.self) { rarity in
                    HStack(spacing: SbuTheme.space3) {
                        VStack(alignment: .leading) {
                            Text(LocalizedStringKey(rarity))
                            Text("\(counts[rarity] ?? 0) copie")
                                .font(.subheadline)
                                .foregroundStyle(SbuTheme.inkMuted)
                        }
                        Spacer()
                        TextField(LocalizedStringKey(rarity), text: text(rarity), prompt: Text(verbatim: "0,00"))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .monospacedDigit()
                            .accessibilityIdentifier("price-\(rarity)")
                        Text(verbatim: "€")
                            .accessibilityHidden(true)
                    }
                }
            } header: {
                Text("Prezzo di una copia")
            } footer: {
                VStack(alignment: .leading, spacing: SbuTheme.space2) {
                    if draft.copiesWithoutPrice > 0 {
                        Text("\(draft.copiesWithoutPrice) copie senza prezzo: restano fuori dai file.")
                            .accessibilityIdentifier("withoutPrice")
                    }
                    if draft.unknownCopies > 0 {
                        Text("\(draft.unknownCopies) copie non più nel catalogo: restano fuori dai file.")
                    }
                }
            }
        }
        .scrollDismissesKeyboard(.immediately)
        .scrollContentBackground(.hidden)
        .background(SbuTheme.paper)
        .navigationTitle("Prezzi")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: texts) { RarityPrices.save(texts) }
        .safeAreaInset(edge: .bottom) {
            NavigationLink("Crea i file") { FilesScreen(draft: draft, close: close) }
                .buttonStyle(SbuButtonStyle(.primary))
                .disabled(draft.lines.isEmpty)
                .accessibilityIdentifier("makeFiles")
                .padding(SbuTheme.space4)
                .background(SbuTheme.paper)
        }
    }

    private var draft: SaleDraft {
        SaleDraft(holdings, prices: texts.compactMapValues(PriceText.price)) { library.catalog?.saleCard(id: $0) }
    }

    private var copiesByRarity: [String: Int] {
        holdings.reduce(into: [:]) { counts, holding in
            if let rarity = library.card(holding.copy.cardID)?.rarity { counts[rarity, default: 0] += holding.quantity }
        }
    }

    private func text(_ rarity: String) -> Binding<String> {
        Binding { texts[rarity] ?? "" } set: { texts[rarity] = $0 }
    }
}

#Preview("Light") {
    NavigationStack {
        PricesScreen(holdings: [Holding(copy: CopyKey(game: "lorcana", cardID: "1", language: "it", finish: "normal"), quantity: 2)], close: {})
    }
    .environment(Library())
}

#Preview("Dark") {
    NavigationStack {
        PricesScreen(holdings: [Holding(copy: CopyKey(game: "lorcana", cardID: "1", language: "it", finish: "normal"), quantity: 2)], close: {})
    }
    .environment(Library())
    .preferredColorScheme(.dark)
}
```

`Sale/FilesScreen.swift`

```swift
import SbuKit
import SwiftUI

/// Last step: the files, ready to share, and the cards to list by hand.
struct FilesScreen: View {
    let draft: SaleDraft
    let close: () -> Void
    @Environment(Library.self) private var library
    @State private var urls: [URL] = []
    @State private var hasFailed = false

    var body: some View {
        let export = export
        List {
            Section {
                SbuFigure(
                    value: export.files.count.formatted(),
                    fullStop: urls.isEmpty ? .waiting : .set,
                    context: Text("file CSV, \(export.files.reduce(0) { $0 + $1.copies }) copie")
                )
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }
            if hasFailed {
                Section {
                    Label("Non riesco a scrivere i file. Libera spazio sull'iPhone e riprova.", systemImage: "exclamationmark.triangle")
                }
            }
            if !export.files.isEmpty {
                Section {
                    ForEach(export.files) { file in
                        VStack(alignment: .leading) {
                            Text(verbatim: file.name)
                            Text("\(file.copies) copie")
                                .font(.subheadline)
                                .foregroundStyle(SbuTheme.inkMuted)
                        }
                    }
                } footer: {
                    Text("Nei file foil spunta tu la casella Foil. Prima di pubblicare, controlla sulla pagina di Cardmarket che carte e prezzi siano giusti.")
                }
            }
            if !export.byHand.isEmpty {
                Section {
                    ForEach(export.byHand, id: \.self) { line in
                        byHand(line)
                    }
                } header: {
                    Text("Da inserire a mano")
                } footer: {
                    Text("Queste carte hanno lo stesso nome di un'altra, o non hanno una pagina su Cardmarket: in un file finirebbero su quella sbagliata.")
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(SbuTheme.paper)
        .navigationTitle("File pronti")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Fine", action: close)
            }
        }
        .safeAreaInset(edge: .bottom) {
            if !urls.isEmpty {
                ShareLink("Condividi i file", items: urls)
                    .buttonStyle(SbuButtonStyle(.primary))
                    .accessibilityIdentifier("shareFiles")
                    .padding(SbuTheme.space4)
                    .background(SbuTheme.paper)
            }
        }
        .task {
            do {
                urls = try ExportFolder.write(export.files)
            } catch {
                hasFailed = true
            }
        }
    }

    private var export: CardmarketExport {
        CardmarketExport(draft.lines, plainFinish: library.pack.finishes.first?.id ?? "")
    }

    @ViewBuilder
    private func byHand(_ line: SaleLine) -> some View {
        let finish = library.pack.finishes.first { $0.id == line.finish }.map { String(localized: $0.label) } ?? line.finish
        let label = VStack(alignment: .leading) {
            Text(verbatim: line.card.name)
            Text(verbatim: "\(line.quantity) × \(line.price.formatted(.currency(code: "EUR"))), \(finish), \(LanguageName.of(line.language)), \(line.condition.name)")
                .font(.subheadline)
                .foregroundStyle(SbuTheme.inkMuted)
        }
        if let url = line.card.cardmarketURL {
            Link(destination: url) { label }
                .tint(SbuTheme.ink)
                .accessibilityHint(Text("Apre la pagina su Cardmarket"))
        } else {
            label
        }
    }
}

#Preview("Light") {
    NavigationStack { FilesScreen(draft: .preview, close: {}) }
        .environment(Library())
}

#Preview("Dark") {
    NavigationStack { FilesScreen(draft: .preview, close: {}) }
        .environment(Library())
        .preferredColorScheme(.dark)
}

private extension SaleDraft {
    static var preview: SaleDraft {
        let holdings = ["1", "5"].map { Holding(copy: CopyKey(game: "lorcana", cardID: $0, language: "it", finish: "normal"), quantity: 2, price: 1) }
        return SaleDraft(holdings, prices: [:]) { Library().catalog?.saleCard(id: $0) }
    }
}
```

- [ ] **Step 6: aggiungi Esporta in `BinderHome`.** Nuovo stato `@State private var isExporting = false`, `.sheet(isPresented: $isExporting) { ExportScreen() }` accanto agli altri fogli, e `actions` diventa:

```swift
    /// Always under the thumb, over the grid's last row.
    private var actions: some View {
        HStack(spacing: SbuTheme.space3) {
            Button("Scansiona", systemImage: "camera.viewfinder") { isScanning = true }
                .buttonStyle(SbuButtonStyle(.primary))
                .accessibilityIdentifier("scan")
            if !entries.isEmpty {
                Button("Esporta") { isExporting = true }
                    .buttonStyle(SbuButtonStyle(.secondary))
                    .accessibilityIdentifier("export")
            }
        }
        .padding(.horizontal, SbuTheme.space4)
        .padding(.vertical, SbuTheme.space2)
        .background(SbuTheme.paper)
    }
```

- [ ] **Step 7: aggiungi le stringhe.** Da `Apps/SbuBinder/SbuBinder`:

```sh
python3 - <<'PY'
import json
path = "Localizable.xcstrings"
data = json.load(open(path))
unit = lambda text: {"stringUnit": {"state": "translated", "value": text}}
plain = {
    "Apre la pagina su Cardmarket": "Opens the page on Cardmarket",
    "Cardmarket": "Cardmarket",
    "Che cosa": "What",
    "Condividi i file": "Share the files",
    "Continua": "Continue",
    "Copie da tenere": "Copies to keep",
    "Crea i file": "Create the files",
    "Da inserire a mano": "To list by hand",
    "Doppioni": "Spares",
    "Esporta": "Export",
    "File pronti": "Files ready",
    "Nei file foil spunta tu la casella Foil. Prima di pubblicare, controlla sulla pagina di Cardmarket che carte e prezzi siano giusti.":
        "In the foil files, tick the Foil box yourself. Before you publish, check on the Cardmarket page that cards and prices are right.",
    "Non riesco a scrivere i file. Libera spazio sull'iPhone e riprova.": "Unable to write the files. Free up space on your iPhone and try again.",
    "Per dove": "Where to",
    "Prezzi": "Prices",
    "Prezzo di una copia": "Price of one copy",
    "Queste carte hanno lo stesso nome di un'altra, o non hanno una pagina su Cardmarket: in un file finirebbero su quella sbagliata.":
        "These cards share their name with another one, or have no page on Cardmarket: in a file they would land on the wrong card.",
    "Tutto": "Everything",
    "Un file per espansione. Li carichi dal computer, con un'estensione del browser. Le carte restano nella collezione: le togli tu quando le hai vendute.":
        "One file per expansion. You load them from a computer, with a browser extension. The cards stay in your collection: you remove them once sold.",
}
plural = {
    "%lld copie da esportare": ("%lld copia da esportare", "%lld copy to export", "%lld copies to export"),
    "%lld copie non più nel catalogo: restano fuori dai file.": ("%lld copia non più nel catalogo: resta fuori dai file.",
        "%lld copy no longer in the catalog: left out of the files.", "%lld copies no longer in the catalog: left out of the files."),
    "%lld copie senza prezzo: restano fuori dai file.": ("%lld copia senza prezzo: resta fuori dai file.",
        "%lld copy without a price: left out of the files.", "%lld copies without a price: left out of the files."),
    "file CSV, %lld copie": ("file CSV, %lld copia", "CSV files, %lld copy", "CSV files, %lld copies"),
}
for it, en in plain.items():
    data["strings"][it] = {"localizations": {"en": unit(en), "it": unit(it)}}
for many, (one, en_one, en_many) in plural.items():
    data["strings"][many] = {"localizations": {
        "en": {"variations": {"plural": {"one": unit(en_one), "other": unit(en_many)}}},
        "it": {"variations": {"plural": {"one": unit(one), "other": unit(many)}}}}}
data["strings"] = dict(sorted(data["strings"].items()))
open(path, "w").write(json.dumps(data, ensure_ascii=False, indent=2, separators=(",", ": ")) + "\n")
PY
```

- [ ] **Step 8: lancia TEST**, poi `SbuBinderSnapshots` con `-only-testing:SbuBinderUITests/BinderFlowTests`. Atteso: passa. Con `SBU_SHOTS_DIR` impostata guarda gli scatti 9, 10 e 11 e confrontali con le schermate approvate.
- [ ] **Step 9: commit:** `Sbu Binder: export spares to Cardmarket files in three steps`.

---

### Task 6: prova sull'iPhone e documenti

**Files:**
- Modify: `CONTEXT.md` (sezione Sbu Binder), `Apps/SbuBinder/README.md`
- Create: `docs/adr/0027-sbu-binder-una-collezione-e-file-per-vendere.md`

- [ ] **Step 1: sull'iPhone di Matteo, sopra la versione che c'è già.** Prima annota il totale delle copie di ogni collezione. Dopo l'aggiornamento il totale unico deve essere la loro somma. Se non lo è, ci si ferma: la copia di prima è in `Application Support/Prima della 2.0`.
- [ ] **Step 2:** scansiona una carta normale e una Enchanted, che deve entrare come foil. Esporta i doppioni, passa i file al computer con AirDrop e caricali con l'estensione, senza pubblicare. Ogni riga deve stare sulla carta giusta.
- [ ] **Step 3: aggiorna `CONTEXT.md`.** Le voci di Sbu Binder diventano:

```markdown
**Collezione** (_Collection_):
Tutte le carte che possiedi. Ce n'è una sola ed è fatta di **Voci**. Non è un mazzo da gioco.
_Avoid_: mazzo, cartella, album, raccoglitore

**Voce** (_Entry_):
Quante copie di una carta possiedi, in una **Finitura**, in una lingua e in una **Condizione**. La stessa carta in foil, in un'altra lingua o più rovinata è un'altra Voce.
_Avoid_: riga, elemento

**Condizione** (_Condition_):
Quanto è rovinata una copia, sulla scala di Cardmarket: da Mint a Poor. Chi non la sceglie ha Near Mint.
_Avoid_: stato, qualità

**Doppione** (_Spare_):
Una copia oltre quelle da tenere di una carta, contando insieme lingue, **Finiture** e **Condizioni**.
_Avoid_: extra, scambio
```

- [ ] **Step 4: scrivi l'ADR 0027**, stato "Proposto", nel formato dell'ADR-0026: una collezione sola, perché lo scopo è uno specchio delle carte possedute e due raccoglitori non si esportano insieme; un tipo per sito, perché i formati esterni restino fuori dal modello; i nomi ripetuti non escono mai senza versione, con l'esito del task 1. Conseguenze: la migrazione non torna indietro, e una copia del database resta sul telefono.
- [ ] **Step 5:** nel README dell'app aggiungi una riga: dopo l'aggiornamento dello script il catalogo va ricostruito, altrimenti l'export non trova le carte.
- [ ] **Step 6: cancella il simulatore di prova e fai il commit:** `Sbu Binder: one collection in the glossary, ADR-0027`.
