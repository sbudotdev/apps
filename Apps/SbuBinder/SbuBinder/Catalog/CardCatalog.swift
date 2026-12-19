import Foundation

/// A pack's catalog: the read-only SQLite file built by `Tools/cards/build_lorcana.py`, in the bundle.
///
/// Names come in the shown language when the catalog has it, otherwise in English, otherwise in any language.
nonisolated final class CardCatalog: Sendable {
    private let reader: SQLiteReader
    /// The languages to show names in, best first, ending with English.
    let languages: [String]

    init(url: URL, language: String) throws(SQLiteReader.Failure) {
        reader = try SQLiteReader(url: url)
        languages = language == "en" ? ["en"] : [language, "en"]
    }

    /// The catalog of `pack` in `bundle`, in the language the app runs in.
    static func bundled(_ pack: GamePack, in bundle: Bundle = .main, language: String = Bundle.main.preferredLocalizations.first ?? "en") -> CardCatalog? {
        guard let url = bundle.url(forResource: pack.catalogResource, withExtension: "sqlite") else { return nil }
        return try? CardCatalog(url: url, language: language)
    }

    /// The best-language text of each card, picked in SQL: a row per card.
    private var cardSelect: String {
        let order = languages.enumerated().map { "WHEN '\($0.element)' THEN \($0.offset)" }.joined(separator: " ")
        return """
            SELECT c.id, c.set_code, c.number, t.name, t.version, c.rarity, c.artists, t.full_identifier
            FROM card c JOIN card_text t ON t.card_id = c.id
            AND t.lang = (SELECT lang FROM card_text WHERE card_id = c.id ORDER BY CASE lang \(order) ELSE 99 END, lang LIMIT 1)
            """
    }

    private func card(_ row: SQLiteReader.Statement) -> CatalogCard {
        CatalogCard(
            id: String(row.integer(0)),
            setCode: row.text(1) ?? "",
            number: row.integer(2),
            name: row.text(3) ?? "",
            version: row.text(4),
            rarity: row.text(5) ?? "",
            artists: row.text(6) ?? "",
            printedLine: row.text(7) ?? ""
        )
    }

    func card(id: String) -> CatalogCard? {
        guard let number = Int(id) else { return nil }
        return (try? reader.rows("\(cardSelect) WHERE c.id = ?", [.integer(number)], card))?.first
    }

    func cards(ids: some Sequence<String>) -> [CatalogCard] {
        ids.compactMap(card(id:))
    }

    /// Every card of a set, by number: the set's checklist.
    func cards(inSet code: String) -> [CatalogCard] {
        (try? reader.rows("\(cardSelect) WHERE c.set_code = ? ORDER BY c.number, c.id", [.text(code)], card)) ?? []
    }

    /// What the shops know about a card; `nil` for a card, or a catalog, without sale data.
    func saleCard(id: String) -> SaleCard? {
        guard let number = Int(id) else { return nil }
        let sql = """
            SELECT s.name, c.rarity, s.finishes, s.cardmarket_id, s.cardmarket_url, s.expansion, s.version, s.is_repeated,
                s.has_lookalike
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
                isNameRepeated: row.integer(7) != 0,
                hasLookalike: row.integer(8) != 0
            )
        })?.first
    }

    /// The cards printed with this line key in any language. Usually one; a few promos share a line.
    func cardIDs(lineKey: String) -> [String] {
        (try? reader.rows("SELECT DISTINCT card_id FROM card_text WHERE line_key = ? ORDER BY card_id", [.text(lineKey)]) { String($0.integer(0)) }) ?? []
    }

    /// Cards whose name, in any language, starts with the words typed, accents ignored.
    func search(_ query: String, limit: Int = 50) -> [CatalogCard] {
        let words = query.split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map { "\"\($0)\"*" }
        guard !words.isEmpty else { return [] }
        let sql = """
            \(cardSelect) WHERE c.id IN (SELECT card_id FROM card_search WHERE card_search MATCH ?)
            ORDER BY c.set_code + 0, c.set_code, c.number LIMIT ?
            """
        return (try? reader.rows(sql, [.text(words.joined(separator: " ")), .integer(limit)], card)) ?? []
    }

    /// The cards that make up their set, Enchanted included; promos and event cards filed under the same set
    /// are left out. A set's own cards share the total printed on their line (`/204`), the most common in it.
    func mainCardIDs() -> Set<String> {
        let sql = """
            WITH k AS (SELECT c.id, c.set_code s,
                (SELECT line_key FROM card_text WHERE card_id = c.id AND line_key IS NOT NULL ORDER BY lang = 'en' DESC LIMIT 1) lk FROM card c),
            t AS (SELECT id, s, CASE WHEN instr(lk, '/') > 0 AND instr(lk, '|') > instr(lk, '/')
                THEN substr(lk, instr(lk, '/') + 1, instr(lk, '|') - instr(lk, '/') - 1) ELSE '' END tot FROM k),
            m AS (SELECT s, tot, count(*) n FROM t GROUP BY s, tot),
            main AS (SELECT s, tot FROM m WHERE n = (SELECT max(n) FROM m m2 WHERE m2.s = m.s))
            SELECT id FROM t WHERE EXISTS (SELECT 1 FROM main WHERE main.s = t.s AND main.tot = t.tot)
            """
        return Set((try? reader.rows(sql) { String($0.integer(0)) }) ?? [])
    }

    /// Every set, in release order, with its name in the shown language and its own cards counted.
    func sets() -> [CardSet] {
        let order = languages.enumerated().map { "WHEN '\($0.element)' THEN \($0.offset)" }.joined(separator: " ")
        let sql = """
            SELECT s.code, s.name
            FROM card_set s
            WHERE s.lang = (SELECT lang FROM card_set WHERE code = s.code ORDER BY CASE lang \(order) ELSE 99 END, lang LIMIT 1)
            ORDER BY s.code GLOB 'Q*', s.code + 0, s.code
            """
        let rows = (try? reader.rows(sql) { ($0.text(0) ?? "", $0.text(1) ?? "") }) ?? []
        let main = mainCardIDs()
        let counts = Dictionary(setCodes().filter { main.contains($0.key) }.map { ($0.value, 1) }, uniquingKeysWith: +)
        return rows.map { CardSet(code: $0.0, name: $0.1, cardCount: counts[$0.0] ?? 0) }
    }

    /// Every card's set code, by card id, for the completion of a collection.
    func setCodes() -> [String: String] {
        let pairs = (try? reader.rows("SELECT id, set_code FROM card") { (String($0.integer(0)), $0.text(1) ?? "") }) ?? []
        return Dictionary(pairs, uniquingKeysWith: { first, _ in first })
    }

    /// The thumbnail, HEIC, about 300 px wide.
    func thumbnail(id: String) -> Data? {
        guard let number = Int(id) else { return nil }
        return (try? reader.rows("SELECT thumb FROM card WHERE id = ?", [.integer(number)]) { $0.data(0) })?.first ?? nil
    }

    /// Every card's feature print (Vision revision 2), stored as float16.
    func featurePrints() -> [(id: String, print: [Float])] {
        (try? reader.rows("SELECT id, print FROM card ORDER BY id") { row in
            let floats: [Float] = row.data(1).map { data in data.withUnsafeBytes { $0.bindMemory(to: Float16.self).map(Float.init) } } ?? []
            return (String(row.integer(0)), floats)
        }) ?? []
    }

    /// The source's whole record for the card in `language`, as JSON: every field, also those the app does not show.
    func sourceRecord(id: String, language: String) -> Data? {
        guard let number = Int(id),
              let packed = (try? reader.rows("SELECT raw_json FROM card_text WHERE card_id = ? AND lang = ?", [.integer(number), .text(language)]) { $0.data(0) })?.first ?? nil
        else { return nil }
        return try? (packed as NSData).decompressed(using: .zlib) as Data
    }

    /// Every card's thumbnail, in id order, or one card in `every`: for the on-device check and
    /// rebuild of the feature prints.
    func thumbnails(every step: Int = 1) -> [(id: String, data: Data)] {
        (try? reader.rows("SELECT id, thumb FROM card WHERE id % ? = 0 ORDER BY id", [.integer(step)]) { row in
            (String(row.integer(0)), row.data(1) ?? Data())
        }) ?? []
    }

    /// A value the build script recorded, like `generated_on` or `print_revision`.
    func meta(_ key: String) -> String? {
        (try? reader.rows("SELECT value FROM meta WHERE key = ?", [.text(key)]) { $0.text(0) })?.first ?? nil
    }
}
