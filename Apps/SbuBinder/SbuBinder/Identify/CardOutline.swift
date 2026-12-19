import CoreGraphics
import Vision

/// The card's four corners in the picture, normalized with the origin at the bottom left (Vision's way).
nonisolated struct CardOutline: Sendable, Hashable {
    let topLeft: CGPoint
    let topRight: CGPoint
    let bottomRight: CGPoint
    let bottomLeft: CGPoint

    init(topLeft: CGPoint, topRight: CGPoint, bottomRight: CGPoint, bottomLeft: CGPoint) {
        self.topLeft = topLeft
        self.topRight = topRight
        self.bottomRight = bottomRight
        self.bottomLeft = bottomLeft
    }

    init(_ rectangle: VNRectangleObservation) {
        self.init(topLeft: rectangle.topLeft, topRight: rectangle.topRight, bottomRight: rectangle.bottomRight, bottomLeft: rectangle.bottomLeft)
    }

    /// The corners in clockwise order as AVFoundation's capture device points: origin at the top left of
    /// the unrotated sensor picture, which is how the camera hands frames to the identifier.
    var captureDevicePoints: [CGPoint] {
        [topLeft, topRight, bottomRight, bottomLeft].map { CGPoint(x: $0.x, y: 1 - $0.y) }
    }
}
