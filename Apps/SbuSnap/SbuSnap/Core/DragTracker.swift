import CoreGraphics
import Foundation

/// Follows the pointer during a window drag and says when an edge has been held long enough to propose a frame.
nonisolated struct DragTracker: Sendable {
    /// The pointer rests this long on an edge before the preview appears.
    static let rest: TimeInterval = 0.12

    /// The display whose edge the pointer is on, and since when.
    private var held: (display: Int, since: TimeInterval)?
    /// Where the pointer first met the bottom edge.
    private var bottomStart: Int?

    /// What the edge under the pointer proposes, and whether it has been held long enough to show it.
    /// - Parameter time: Any clock in seconds that only goes forward.
    /// - Returns: The zone, and how long to wait before asking again with the same point; zero when it is ready.
    mutating func update(
        point: CGPoint, time: TimeInterval, displays: [Display], settings: EdgeSettings
    ) -> (zone: EdgeZone, wait: TimeInterval)? {
        guard let zone = EdgeZone.zone(for: point, in: displays, settings: settings, bottomStart: bottomStart) else {
            held = nil
            bottomStart = nil
            return nil
        }
        bottomStart = zone.bottomThird.map { bottomStart ?? $0 }
        if held?.display != zone.display {
            held = (zone.display, time)
        }
        let needed = zone.isShared ? settings.sharedPause : Self.rest
        return (zone, max(0, needed - (time - (held?.since ?? time))))
    }
}
