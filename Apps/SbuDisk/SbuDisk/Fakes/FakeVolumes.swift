import Foundation
import Synchronization

/// Volumes made in memory; `list` can change to play a mount or an eject.
nonisolated final class FakeVolumes: VolumeListing, Sendable {
    private let state: Mutex<[VolumeInfo]>

    init(_ volumes: [VolumeInfo] = FakeVolumes.sample) {
        state = Mutex(volumes)
    }

    var list: [VolumeInfo] {
        get { state.withLock { $0 } }
        set { state.withLock { $0 = newValue } }
    }

    func volumes() -> [VolumeInfo] {
        list
    }

    static let startup = VolumeInfo(url: URL(filePath: "/"), name: "Macintosh HD", capacity: 494_000_000_000, free: 182_400_000_000, purgeable: 21_000_000_000, isStartup: true)
    static let external = VolumeInfo(url: URL(filePath: "/Volumes/Archivio"), name: "Archivio", capacity: 2_000_000_000_000, free: 640_000_000_000)
    static let network = VolumeInfo(url: URL(filePath: "/Volumes/NAS"), name: "NAS di casa", capacity: 8_000_000_000_000, free: 3_100_000_000_000, isNetwork: true)
    static let sample = [startup, external, network]
}
