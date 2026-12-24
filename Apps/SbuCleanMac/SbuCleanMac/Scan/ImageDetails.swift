import Foundation

/// What an image file says about itself without being decoded.
nonisolated struct ImageDetails: Equatable, Sendable {
    var pixelWidth = 0
    var pixelHeight = 0
    var captureDate: Date?
    /// A camera wrote its name in the file: a PNG without one is a screenshot.
    var hasCamera = false
}
