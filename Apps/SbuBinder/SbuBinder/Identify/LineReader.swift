import CoreImage
import Vision

/// Reads a pack's identifying line on a straightened card, with Vision's text recognition run only on
/// the line's strip: on a whole frame the print is too small to read.
nonisolated enum LineReader {
    /// The first identifying line found, trying each region with the card upright, then upside down.
    static func read(card: CIImage, pack: GamePack, context: CIContext) -> (reading: LineReading, texts: [String])? {
        var seen: [String] = []
        for flipped in [false, true] {
            let upright = flipped ? card.oriented(.down) : card
            let size = upright.extent.size
            for region in pack.lineRegions {
                let rect = CGRect(
                    x: region.rect.minX * size.width,
                    y: (1 - region.rect.maxY) * size.height,
                    width: region.rect.width * size.width,
                    height: region.rect.height * size.height
                )
                let strip = upright.cropped(to: rect).oriented(region.orientation)
                guard let image = context.createCGImage(strip, from: strip.extent) else { continue }
                let texts = recognize(image)
                seen += texts
                if let reading = texts.lazy.compactMap(pack.readLine).first {
                    return (reading, seen)
                }
            }
        }
        return nil
    }

    /// Every way Vision reads the strip: each piece's best guesses, then the pieces joined, since a
    /// line can come back as "1/204", "EN", "1".
    static func recognize(_ image: CGImage) -> [String] {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = false
        request.minimumTextHeight = 0
        guard (try? VNImageRequestHandler(cgImage: image).perform([request])) != nil else { return [] }
        let observations = (request.results ?? []).sorted { $0.boundingBox.minX < $1.boundingBox.minX }
        let pieces = observations.flatMap { $0.topCandidates(3).map(\.string) }
        let joined = observations.compactMap { $0.topCandidates(1).first?.string }.joined(separator: " ")
        return pieces + [joined]
    }
}
