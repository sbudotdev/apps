/// A secret word and the hint the impostor may see: a nearby word to bluff with.
nonisolated struct Word: Codable, Hashable, Sendable {
    var word: String
    /// Always set in the bundled decks; optional in custom categories.
    var hint: String?
}
