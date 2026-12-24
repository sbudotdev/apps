import Foundation

/// The most time two similar photos can be apart to count as a series.
nonisolated struct TimeGap: Codable, Equatable, Sendable {
    static let secondsRange = 1...3600

    /// Off: photos any time apart can be grouped.
    var isOn = false
    var seconds = 60
    /// Screenshots keep the limit even when it is off for photos: two screens of the same app
    /// look alike without being copies.
    var holdsForScreenshots = true

    /// The limit for a pair; `nil` for none.
    func limit(forScreenshots: Bool) -> TimeInterval? {
        isOn || (forScreenshots && holdsForScreenshots) ? TimeInterval(seconds) : nil
    }
}
