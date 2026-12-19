/// A card the identifier thinks it sees.
nonisolated struct Candidate: Sendable, Hashable {
    enum Source: Sendable, Hashable {
        /// The identifying line was read and found in the catalog.
        case line
        /// The illustration looked like this card's.
        case art
    }

    let cardID: String
    let source: Source
    /// 0 to 1. A line match is 1; an art match falls with the distance between feature prints.
    let confidence: Double
}
