import Foundation

/// The volumes the Finder shows, read from URL resource values.
nonisolated struct SystemVolumes: VolumeListing {
    private static let keys: Set<URLResourceKey> = [
        .volumeLocalizedNameKey, .volumeTotalCapacityKey, .volumeAvailableCapacityKey,
        .volumeAvailableCapacityForImportantUsageKey, .volumeIsLocalKey, .volumeIsRootFileSystemKey,
    ]

    func volumes() -> [VolumeInfo] {
        let urls = FileManager.default.mountedVolumeURLs(includingResourceValuesForKeys: Array(Self.keys), options: .skipHiddenVolumes) ?? []
        return urls.compactMap(Self.info).sorted { $0.isStartup && !$1.isStartup }
    }

    private static func info(_ url: URL) -> VolumeInfo? {
        guard let values = try? url.resourceValues(forKeys: keys), let capacity = values.volumeTotalCapacity, capacity > 0 else { return nil }
        let free = Int64(values.volumeAvailableCapacity ?? 0)
        return VolumeInfo(
            url: url,
            name: values.volumeLocalizedName ?? url.lastPathComponent,
            capacity: Int64(capacity),
            free: free,
            // What the Finder calls available counts the space the system can free by itself.
            purgeable: max((values.volumeAvailableCapacityForImportantUsage ?? 0) - free, 0),
            isStartup: values.volumeIsRootFileSystem ?? false,
            isNetwork: !(values.volumeIsLocal ?? true)
        )
    }
}
