import Foundation

/// One photo, video or file found in a source, with what the rules and the screens read.
nonisolated struct PhotoItem: Identifiable, Hashable, Sendable {
    /// The file path, or `photos:` plus the PhotoKit identifier: unique across sources.
    let id: String
    var location: ItemLocation
    var sourceID: UUID
    /// The file name, extension included.
    var name: String
    /// The containing folder as the screens show it.
    var folder: String
    var byteSize: Int64 = 0
    var pixelWidth = 0
    var pixelHeight = 0
    /// When the picture was taken; the file's creation date when it does not say.
    var captureDate: Date?
    /// The file's modification date at the scan: a different one at removal means it changed.
    var modificationDate: Date?
    var isRAW = false
    var isFavorite = false
    var isEdited = false
    var isScreenshot = false
    var kind: ItemKind = .image
    /// In the Photos library but not downloaded from iCloud: compared by the thumbnail the Mac has.
    var isCloudOnly = false
    /// The Laplacian variance of the picture analysed: higher is sharper. Zero when not measured.
    var sharpness: Float = 0

    var pixelCount: Int {
        pixelWidth * pixelHeight
    }

    var fileURL: URL? {
        if case .file(let url) = location { url } else { nil }
    }

    var libraryIdentifier: String? {
        if case .library(let identifier) = location { identifier } else { nil }
    }
}
