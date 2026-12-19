import CoreImage
import CoreImage.CIFilterBuiltins
import Vision

/// Finds the card in a picture and returns it flat, upright, at the catalog's full-render size.
nonisolated enum CardStraightener {
    /// The size official renders have, so regions line up with the catalog's.
    static let canonicalHeight: CGFloat = 2048

    /// The ways the picture can hold the card, most likely first: the largest card-shaped rectangle
    /// flattened, then the whole picture when it already has a card's shape (a scan, a tight crop, a
    /// render whose edges are the card's). Empty when there is no card. The outline is the rectangle
    /// found, when one was.
    static func straighten(_ image: CIImage, aspectRatio: CGFloat) -> (cards: [CIImage], outline: CardOutline?) {
        let extent = image.extent
        guard extent.width > 0, extent.height > 0 else { return ([], nil) }
        var cards: [CIImage] = []
        var outline: CardOutline?
        if let found = rectangle(in: image, aspectRatio: aspectRatio) {
            outline = CardOutline(found)
            let quad = pixels(found, in: extent)
            let flat = image.applyingFilter("CIPerspectiveCorrection", parameters: [
                "inputTopLeft": CIVector(cgPoint: quad.topLeft),
                "inputTopRight": CIVector(cgPoint: quad.topRight),
                "inputBottomLeft": CIVector(cgPoint: quad.bottomLeft),
                "inputBottomRight": CIVector(cgPoint: quad.bottomRight),
            ])
            cards.append(canonical(flat, aspectRatio: aspectRatio))
        }
        let shape = min(extent.width, extent.height) / max(extent.width, extent.height)
        if abs(shape - aspectRatio) < 0.03 {
            cards.append(canonical(image, aspectRatio: aspectRatio))
        }
        return (cards, outline)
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

    /// The largest card-shaped rectangle, normalized to the picture.
    private static func rectangle(in image: CIImage, aspectRatio: CGFloat) -> VNRectangleObservation? {
        let request = VNDetectRectanglesRequest()
        request.minimumAspectRatio = VNAspectRatio(aspectRatio - 0.1)
        request.maximumAspectRatio = VNAspectRatio(min(aspectRatio + 0.1, 1))
        request.minimumSize = 0.25
        request.quadratureTolerance = 25
        request.minimumConfidence = 0.5
        request.maximumObservations = 4
        guard (try? VNImageRequestHandler(ciImage: image).perform([request])) != nil else { return nil }
        return request.results?.max { area($0) < area($1) }
    }

    /// The rectangle's corners in the picture's pixel coordinates.
    private static func pixels(_ found: VNRectangleObservation, in extent: CGRect) -> (topLeft: CGPoint, topRight: CGPoint, bottomLeft: CGPoint, bottomRight: CGPoint) {
        func point(_ normalized: CGPoint) -> CGPoint {
            CGPoint(x: extent.minX + normalized.x * extent.width, y: extent.minY + normalized.y * extent.height)
        }
        return (point(found.topLeft), point(found.topRight), point(found.bottomLeft), point(found.bottomRight))
    }

    private static func area(_ rectangle: VNRectangleObservation) -> CGFloat {
        rectangle.boundingBox.width * rectangle.boundingBox.height
    }
}
