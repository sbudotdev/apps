/// Burst mode's judge: saves a card only when several frames in a row agree, and the same card again
/// only after it has left the frame (a second copy, not the same one still in view).
nonisolated struct FrameVoter: Sendable {
    enum Frame: Sendable, Hashable {
        /// No card in the picture.
        case noCard
        /// A card, but not one the identifier is sure of.
        case unknown
        case card(String)
    }

    let framesNeeded: Int
    private var streak: (id: String, count: Int)?
    private var lastConfirmed: String?
    private var cardLeft = true

    init(framesNeeded: Int = 3) {
        self.framesNeeded = framesNeeded
    }

    /// The card to save after this frame, if any.
    mutating func add(_ frame: Frame) -> String? {
        switch frame {
        case .noCard:
            streak = nil
            cardLeft = true
            return nil
        case .unknown:
            streak = nil
            return nil
        case .card(let id):
            let count = streak?.id == id ? streak!.count + 1 : 1
            streak = (id, count)
            guard count == framesNeeded, id != lastConfirmed || cardLeft else { return nil }
            lastConfirmed = id
            cardLeft = false
            return id
        }
    }
}
