import CoreImage
import CoreImage.CIFilterBuiltins
import Vision

/// Finds the card in a picture and returns it flat, upright, at the catalog's full-render size.
nonisolated enum CardStraightener {
    /// The size official renders have, so regions line up with the catalog's.
    static let canonicalHeight: CGFloat = 2048

    /// The card flattened; `nil` when no card-shaped rectangle is in the picture. A picture that is
    /// already just the card (a scan, a crop) is taken as it is.
    static func straighten(_ image: CIImage, aspectRatio: CGFloat) -> CIImage? {
        let extent = image.extent
        guard extent.width > 0, extent.height > 0 else { return nil }
        if let quad = rectangle(in: image, aspectRatio: aspectRatio) {
            let flat = image.applyingFilter("CIPerspectiveCorrection", parameters: [
                "inputTopLeft": CIVector(cgPoint: quad.topLeft),
                "inputTopRight": CIVector(cgPoint: quad.topRight),
                "inputBottomLeft": CIVector(cgPoint: quad.bottomLeft),
                "inputBottomRight": CIVector(cgPoint: quad.bottomRight),
            ])
            return canonical(flat, aspectRatio: aspectRatio)
        }
        let shape = min(extent.width, extent.height) / max(extent.width, extent.height)
        return abs(shape - aspectRatio) < 0.03 ? canonical(image, aspectRatio: aspectRatio) : nil
    }

    /// Portrait, origin at zero, `canonicalHeight` tall.
    private static func canonical(_ image: CIImage, aspectRatio: CGFloat) -> CIImage {
        // A card held sideways comes out landscape: stand it up. Upside down is the reader's problem.
        var card = image.extent.width > image.extent.height ? image.oriented(.right) : image
        card = card.transformed(by: CGAffineTransform(translationX: -card.extent.minX, y: -card.extent.minY))
        let scaleY = canonicalHeight / card.extent.height
        let scaleX = canonicalHeight * aspectRatio / card.extent.width
        return card.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))
    }

    /// The largest card-shaped rectangle, in the image's pixel coordinates.
    private static func rectangle(in image: CIImage, aspectRatio: CGFloat) -> (topLeft: CGPoint, topRight: CGPoint, bottomLeft: CGPoint, bottomRight: CGPoint)? {
        let request = VNDetectRectanglesRequest()
        request.minimumAspectRatio = VNAspectRatio(aspectRatio - 0.1)
        request.maximumAspectRatio = VNAspectRatio(min(aspectRatio + 0.1, 1))
        request.minimumSize = 0.25
        request.quadratureTolerance = 25
        request.minimumConfidence = 0.5
        request.maximumObservations = 4
        guard (try? VNImageRequestHandler(ciImage: image).perform([request])) != nil,
              let best = request.results?.max(by: { area($0) < area($1) }) else { return nil }
        let extent = image.extent
        func point(_ normalized: CGPoint) -> CGPoint {
            CGPoint(x: extent.minX + normalized.x * extent.width, y: extent.minY + normalized.y * extent.height)
        }
        return (point(best.topLeft), point(best.topRight), point(best.bottomLeft), point(best.bottomRight))
    }

    private static func area(_ rectangle: VNRectangleObservation) -> CGFloat {
        rectangle.boundingBox.width * rectangle.boundingBox.height
    }
}
