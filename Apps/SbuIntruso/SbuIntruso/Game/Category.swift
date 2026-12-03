/// A bundled category: the same id in every language, its own title and words in each.
nonisolated struct Category: Codable, Hashable, Identifiable, Sendable {
    var id: String
    var title: String
    /// An SF Symbol.
    var symbol: String
    var words: [Word]

    /// The 24 bundled categories, in the order the list shows them.
    static let bundledIDs = [
        "food", "home-cooking", "animals", "home", "city", "travel", "nature", "sea", "mountains", "sports", "school", "jobs",
        "transport", "clothes", "body", "music", "parties", "toys", "everyday-things", "technology", "supermarket",
        "fairy-tales", "emotions", "actions",
    ]
}
