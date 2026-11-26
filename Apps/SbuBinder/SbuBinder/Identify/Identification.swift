/// What one picture says: whether a card was in it, the line read on it and the cards it may be, best first.
nonisolated struct Identification: Sendable, Hashable {
    let foundCard: Bool
    let line: LineReading?
    let candidates: [Candidate]
    /// Where the card is in the picture, to draw around it.
    var outline: CardOutline? = nil

    static let noCard = Identification(foundCard: false, line: nil, candidates: [])

    /// The card when the line named exactly one, or the art match is clear enough to save without asking.
    var sureCardID: String? {
        guard let best = candidates.first else { return nil }
        if best.source == .line { return candidates.count == 1 ? best.cardID : nil }
        // shortcut: the art threshold is a guess until it is calibrated on real photos (SbuBinderTests/Photos).
        return best.confidence >= 0.8 ? best.cardID : nil
    }
}
