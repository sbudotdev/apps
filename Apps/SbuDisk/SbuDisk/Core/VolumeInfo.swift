import Foundation

/// A mounted volume, as the opening screen shows it.
nonisolated struct VolumeInfo: Sendable, Identifiable, Equatable {
    var url: URL
    var name: String
    var capacity: Int64
    /// Bytes free right now.
    var free: Int64
    /// Bytes the system can free on its own when space is needed; 0 when it does not say.
    var purgeable: Int64 = 0
    var isStartup = false
    var isNetwork = false

    var id: URL { url }

    var used: Int64 {
        capacity - free
    }
}
