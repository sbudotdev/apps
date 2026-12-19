import Foundation

/// The files for Cardmarket's bulk listing page, filled by the browser extension cardmarket-bulk-import.
///
/// The extension finds cards by name alone, on the page of one expansion, and leaves the foil box to you:
/// one file per expansion, with the foils apart. Its search is fuzzy, so a card with a lookalike never goes in a file.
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
        guard !card.hasLookalike else { return nil }
        guard card.isNameRepeated else { return card.name }
        guard repeatedNames == .withVersion, let version = card.version else { return nil }
        return "\(card.name) (V.\(version))"
    }

    /// "Italian" for `it`: Cardmarket's English names, which the extension knows.
    private static func language(_ code: String) -> String {
        Locale(identifier: "en").localizedString(forLanguageCode: code) ?? code
    }
}
