/// Scores an imitation of a reversed phrase: it reverses the imitation and measures how close it comes to the original.
///
/// The distance is relative: the DTW distance of the reversed imitation, divided by the distance of the imitation
/// as recorded. A different voice raises both by about the same amount, so the ratio mostly measures the phrase.
/// A perfect imitation gives 0; someone who says the phrase forwards, or anything else, gives about 1 or more.
nonisolated struct Scorer {
    enum Failure: Error, Equatable {
        /// Less than half a second of voice in one of the clips: the attempt does not count.
        case empty
    }

    /// Ratio at or below which the score is 100, and at or above which it is 0. Calibrated on the synthetic
    /// voices in the test fixtures; to recheck with real voices on the phone before launch.
    static let best: Float = 0.35
    static let worst: Float = 0.95
    static let minimumVoice = 0.5

    private let features = LogMel()

    /// From 0 to 100.
    func score(original: AudioClip, imitation: AudioClip) throws(Failure) -> Int {
        Self.score(forRatio: try ratio(original: original, imitation: imitation))
    }

    func ratio(original: AudioClip, imitation: AudioClip) throws(Failure) -> Float {
        let reference = original.trimmingSilence()
        let attempt = imitation.trimmingSilence()
        guard reference.duration >= Self.minimumVoice, attempt.duration >= Self.minimumVoice else { throw .empty }
        let target = features.features(of: reference)
        let recorded = features.features(of: attempt)
        guard let reversed = DTW.distance(target, recorded.reversed()), let asRecorded = DTW.distance(target, recorded) else {
            throw .empty
        }
        return asRecorded > 0 ? reversed / asRecorded : .infinity
    }

    static func score(forRatio ratio: Float) -> Int {
        let share = (worst - ratio) / (worst - best)
        return Int((100 * min(max(share, 0), 1)).rounded())
    }
}
