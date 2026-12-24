import Foundation

/// The mounted volumes. The system sits behind this, so tests and previews run on fakes.
nonisolated protocol VolumeListing: Sendable {
    /// Every volume the Finder shows, the startup volume first.
    func volumes() -> [VolumeInfo]
}
