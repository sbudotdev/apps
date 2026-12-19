import CoreGraphics
import ImageIO

/// Where an identifying line can sit on a card standing upright.
nonisolated struct LineRegion: Sendable, Hashable {
    /// In top-left normalized coordinates of the card.
    let rect: CGRect
    /// How the crop must be turned so the text reads left to right: `.up` for a line printed
    /// horizontally, `.right` for a line printed bottom to top along the right edge.
    let orientation: CGImagePropertyOrientation
}
