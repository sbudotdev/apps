import CoreGraphics
import Foundation
import Observation

/// Loads the pictures the screens show, off the main actor, and keeps the recent ones.
@Observable
final class ThumbnailStore {
    private final class Box {
        let image: CGImage

        init(_ image: CGImage) {
            self.image = image
        }
    }

    @ObservationIgnored private let cache = NSCache<NSString, Box>()
    @ObservationIgnored private let library: any PhotoLibraryReading

    init(library: any PhotoLibraryReading = PhotoKitLibrary()) {
        self.library = library
        cache.countLimit = 600
    }

    /// The item's picture, about `side` pixels on its longer side; `nil` for what has none.
    func image(for item: PhotoItem, side: Int) async -> CGImage? {
        let key = "\(item.id)|\(side)" as NSString
        if let box = cache.object(forKey: key) {
            return box.image
        }
        let image: CGImage? = switch item.location {
        case .file(let url): await Self.decode(url, side: side)
        case .library(let identifier): await library.image(for: identifier, side: side)
        }
        if let image {
            cache.setObject(Box(image), forKey: key)
        }
        return image
    }

    @concurrent
    private static func decode(_ url: URL, side: Int) async -> CGImage? {
        ImageFile.image(at: url, side: side)
    }
}
