/// Everything the game keeps on the device, in one file. The round in play is not saved.
nonisolated struct SavedState: Codable, Equatable, Sendable {
    var players: [String] = []
    var settings = RoundSettings()
    var history = Draw.History()
    var groups: [PlayerGroup] = []
    var customCategories: [CustomCategory] = []
    var decks = Decks()
    var language = DeckLanguage.deviceDefault
}
