import Foundation

/// The tone that pushes water out of the speaker grille: low enough to move the membrane a long
/// way, the frequency the public water-eject tools use, for half a minute at a time.
nonisolated enum WaterEject {
    static let frequency = 165.0
    static let duration = Duration.seconds(30)

    /// Whole seconds until `until`, rounded up, so the count starts at 30 and reads 0 only at the end.
    static func secondsLeft(until: Date, at now: Date) -> Int {
        max(0, Int(until.timeIntervalSince(now).rounded(.up)))
    }
}
