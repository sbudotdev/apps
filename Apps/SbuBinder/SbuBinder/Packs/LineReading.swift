/// What an identifying line says: the key that finds the card in its catalog and the language of the copy.
nonisolated struct LineReading: Sendable, Hashable {
    /// The catalog's `line_key`: the line without its language.
    let key: String
    /// Lowercased ISO 639-1 code of the copy, like `it`.
    let language: String
}
