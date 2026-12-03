/// Shuffled decks saved on the device: a word or question comes back only after the whole deck.
nonisolated struct Decks: Codable, Equatable, Sendable {
    /// Indices still to play, by deck key (`it/food`, `en/questions`, `custom/<uuid>`).
    private var remaining: [String: [Int]] = [:]

    /// The next index of a deck of `count` items; a new shuffle when the deck is empty or changed size.
    mutating func next(in key: String, count: Int, using rng: inout some RandomNumberGenerator) -> Int {
        var deck = remaining[key] ?? []
        if deck.isEmpty || deck.contains(where: { $0 >= count }) {
            deck = Array(0..<count).shuffled(using: &rng)
        }
        let index = deck.removeLast()
        remaining[key] = deck
        return index
    }
}
