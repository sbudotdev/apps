/// What the group chose for its rounds; saved with a group.
nonisolated struct RoundSettings: Codable, Equatable, Sendable {
    enum Mode: String, Codable, CaseIterable, Sendable {
        case word
        case question
    }

    var mode = Mode.word
    /// Bundled category ids and custom category UUIDs.
    var categoryIDs = Set(Category.bundledIDs)
    var impostors = 1
    var showsHint = true
    /// Discussion countdown in minutes, 1–10; 0 is off.
    var timerMinutes = 0
}
