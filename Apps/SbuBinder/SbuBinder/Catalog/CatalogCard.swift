/// One card of a pack's catalog, with its text in the language the app shows.
nonisolated struct CatalogCard: Sendable, Hashable, Identifiable {
    /// The catalog's unique code for the card, the same in every language.
    let id: String
    let setCode: String
    let number: Int
    let name: String
    /// The subtitle of a character ("On Human Legs"); `nil` for cards without one.
    let version: String?
    let rarity: String
    let artists: String
    /// The bottom line as printed on the copy in the shown language, like "1/204 • IT • 3".
    let printedLine: String
}
