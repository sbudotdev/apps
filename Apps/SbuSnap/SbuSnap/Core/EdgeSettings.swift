import Foundation

/// How dragging to the edges behaves.
nonisolated struct EdgeSettings: Codable, Equatable, Sendable {
    /// The whole behaviour.
    var isOn = true
    var left = true
    var right = true
    var top = true
    var bottom = true
    var corners = true
    /// Seconds the pointer must stay on an edge shared by two displays before it proposes a frame.
    var sharedPause: TimeInterval = 0.5

    static let sharedPauseRange: ClosedRange<TimeInterval> = 0.2...1.5
}
