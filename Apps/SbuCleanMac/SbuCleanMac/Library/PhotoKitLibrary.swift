import AppKit
import Photos
import UniformTypeIdentifiers

/// The system Photos library through PhotoKit. Nothing is ever downloaded from iCloud.
nonisolated struct PhotoKitLibrary: PhotoLibraryReading {
    static let idPrefix = "photos:"

    func access() -> LibraryAccess {
        Self.access(for: PHPhotoLibrary.authorizationStatus(for: .readWrite))
    }

    func requestAccess() async -> LibraryAccess {
        Self.access(for: await PHPhotoLibrary.requestAuthorization(for: .readWrite))
    }

    @concurrent
    func items(sourceID: UUID) async -> [PhotoItem] {
        var items: [PhotoItem] = []
        let folder = String(localized: "Libreria Foto")
        PHAsset.fetchAssets(with: nil).enumerateObjects { asset, _, _ in
            guard asset.mediaType == .image || asset.mediaType == .video else { return }

            let resources = PHAssetResource.assetResources(for: asset)
            let original = resources.first { $0.type == .photo || $0.type == .video } ?? resources.first
            var item = PhotoItem(
                id: Self.idPrefix + asset.localIdentifier,
                location: .library(asset.localIdentifier),
                sourceID: sourceID,
                name: original?.originalFilename ?? asset.localIdentifier,
                folder: folder
            )
            // PhotoKit has no public size or local-availability for a resource; these keys are the
            // ones Sbu Clean on iPhone reads, and a missing value only means "unknown".
            item.byteSize = resources.reduce(0) { $0 + (($1.value(forKey: "fileSize") as? NSNumber)?.int64Value ?? 0) }
            item.isCloudOnly = (original?.value(forKey: "locallyAvailable") as? NSNumber)?.boolValue == false
            item.pixelWidth = asset.pixelWidth
            item.pixelHeight = asset.pixelHeight
            item.captureDate = asset.creationDate
            item.modificationDate = asset.modificationDate
            item.isRAW = resources.contains { $0.type == .alternatePhoto } || (original.flatMap { UTType($0.uniformTypeIdentifier) }?.conforms(to: .rawImage) ?? false)
            item.isFavorite = asset.isFavorite
            item.isEdited = asset.hasAdjustments
            item.isScreenshot = asset.mediaSubtypes.contains(.photoScreenshot)
            item.kind = asset.mediaType == .video ? .video : .image
            items.append(item)
        }
        return items
    }

    func image(for identifier: String, side: Int) async -> CGImage? {
        guard let asset = PHAsset.fetchAssets(withLocalIdentifiers: [identifier], options: nil).firstObject else { return nil }

        if let image = await Self.request(asset, side: side, mode: .highQualityFormat) {
            return image
        }
        // Only in iCloud: the thumbnail the Mac already has.
        return await Self.request(asset, side: side, mode: .fastFormat)
    }

    /// One picture for the asset; these delivery modes call the handler once.
    private static func request(_ asset: PHAsset, side: Int, mode: PHImageRequestOptionsDeliveryMode) async -> CGImage? {
        let options = PHImageRequestOptions()
        options.deliveryMode = mode
        options.resizeMode = .fast
        options.isNetworkAccessAllowed = false
        return await withCheckedContinuation { continuation in
            PHImageManager.default().requestImage(
                for: asset,
                targetSize: CGSize(width: side, height: side),
                contentMode: .aspectFit,
                options: options
            ) { image, _ in
                continuation.resume(returning: image?.cgImage(forProposedRect: nil, context: nil, hints: nil))
            }
        }
    }

    @concurrent
    func existing(_ identifiers: [String]) async -> Set<String> {
        var found: Set<String> = []
        PHAsset.fetchAssets(withLocalIdentifiers: identifiers, options: nil).enumerateObjects { asset, _, _ in
            found.insert(asset.localIdentifier)
        }
        return found
    }

    func delete(_ identifiers: [String]) async throws {
        try await PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.deleteAssets(PHAsset.fetchAssets(withLocalIdentifiers: identifiers, options: nil))
        }
    }

    private static func access(for status: PHAuthorizationStatus) -> LibraryAccess {
        switch status {
        case .authorized, .limited: .allowed
        case .notDetermined: .notAsked
        default: .denied
        }
    }
}
