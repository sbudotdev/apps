import CoreImage
import Foundation
import Testing
@testable import SbuBinder

/// Identification on real pictures, from `SbuBinderTests/Photos` (git-ignored: copyrighted art).
///
/// - `Photos/official/`: official renders with their `expected.json`, saved by
///   `python3 Tools/cards/build_lorcana.py --test-images 60`.
/// - Any other folder: your photos, named `<card id>-<language>[-anything].jpg|heic|png`, like `1-it-foil.jpg`.
///
/// Skipped when there are no pictures. Prints the recognition rate with OCR only and with the
/// illustration fallback. On the simulator Vision gives no real feature prints, so the fallback rate
/// only means something on a device or a Mac.
struct PhotoRecognitionTests {
    nonisolated static let photos = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appending(path: "Photos")

    nonisolated struct Sample: Sendable, CustomTestStringConvertible {
        let url: URL
        let cardID: String
        let language: String
        var testDescription: String { url.lastPathComponent }
    }

    nonisolated static var samples: [Sample] {
        let files = (FileManager.default.enumerator(at: photos, includingPropertiesForKeys: nil)?.allObjects as? [URL]) ?? []
        return files.filter { ["jpg", "jpeg", "heic", "png"].contains($0.pathExtension.lowercased()) }.compactMap { url in
            let parts = url.deletingPathExtension().lastPathComponent.split(separator: "-")
            guard parts.count >= 2, Int(parts[0]) != nil else { return nil }
            return Sample(url: url, cardID: String(parts[0]), language: String(parts[1]).lowercased())
        }.sorted { $0.url.path < $1.url.path }
    }

    @Test(.enabled(if: !samples.isEmpty, "No pictures in SbuBinderTests/Photos"))
    func recognitionRate() async throws {
        let catalog = try #require(CardCatalog.bundled(.lorcana))
        let ocrOnly = CardIdentifier(pack: .lorcana, catalog: catalog, prints: nil)
        let withArt = CardIdentifier(pack: .lorcana, catalog: catalog, prints: PrintIndex(catalog.featurePrints()))
        var lines = 0, languages = 0, fallbacks = 0
        var misses: [String] = []
        for sample in Self.samples {
            let image = try #require(CIImage(contentsOf: sample.url, options: [.applyOrientationProperty: true]))
            let byLine = await ocrOnly.identify(image)
            if byLine.candidates.contains(where: { $0.cardID == sample.cardID }) {
                lines += 1
                if byLine.line?.language == sample.language { languages += 1 }
                continue
            }
            let byArt = await withArt.identify(image)
            if byArt.candidates.first?.cardID == sample.cardID {
                fallbacks += 1
            } else {
                misses.append("\(sample.url.lastPathComponent): found=\(byLine.foundCard) line=\(byLine.line?.key ?? "-") art=\(byArt.candidates.first?.cardID ?? "-")")
            }
        }
        let total = Self.samples.count
        let report = """
            pictures: \(total)
            OCR only: \(lines)/\(total) (\(percent(lines, total))), language right: \(languages)/\(lines)
            OCR + fallback: \(lines + fallbacks)/\(total) (\(percent(lines + fallbacks, total)))
            missed:
            \(misses.joined(separator: "\n"))
            """
        print(report)
        Attachment.record(report, named: "recognition.txt")
        #expect(lines > 0)
    }

    /// The official renders turned into camera frames: the card tilted in perspective on a table, slightly
    /// blurred and JPEG-compressed. Harder than the flat renders, softer than a real foil under a lamp:
    /// it checks rectangle detection and the small print, not glare. The app films in 4K (2160 high).
    ///
    /// Known limit: on a small card the variant letter of 4a…4e/204 reads as a digit (4a → 42), a real line
    /// of another card. Only those five cards, and only far from the lens.
    @Test(.enabled(if: !samples.isEmpty, "No pictures in SbuBinderTests/Photos"), arguments: [
        (frameHeight: 2160.0, cardHeight: 0.45, tilt: 0.08, minimum: 0.9),
        (frameHeight: 2160.0, cardHeight: 0.8, tilt: 0.12, minimum: 0.9),
        (frameHeight: 1080.0, cardHeight: 0.85, tilt: 0.06, minimum: 0.9),
        (frameHeight: 1080.0, cardHeight: 0.55, tilt: 0.04, minimum: 0.6),
    ])
    func recognitionRateOnSimulatedCameraFrames(frameHeight: Double, cardHeight: Double, tilt: Double, minimum: Double) async throws {
        let catalog = try #require(CardCatalog.bundled(.lorcana))
        let identifier = CardIdentifier(pack: .lorcana, catalog: catalog, prints: nil)
        let samples = Self.samples.filter { $0.url.path.contains("/official/") }
        var hits = 0
        var misses: [String] = []
        for sample in samples {
            let render = try #require(CIImage(contentsOf: sample.url))
            let frame = try #require(Self.cameraFrame(of: render, frameHeight: frameHeight, cardHeight: cardHeight, tilt: tilt))
            let result = await identifier.identify(frame)
            if result.candidates.contains(where: { $0.cardID == sample.cardID }) {
                hits += 1
            } else {
                misses.append("\(sample.url.lastPathComponent): found=\(result.foundCard) line=\(result.line?.key ?? "-")")
            }
        }
        let report = "simulated frames \(Int(frameHeight)) high, card \(cardHeight) of the height, tilt \(tilt): \(hits)/\(samples.count) (\(percent(hits, samples.count)))\n\(misses.joined(separator: "\n"))"
        print(report)
        Attachment.record(report, named: "simulated-\(Int(frameHeight))-\(cardHeight).txt")
        #expect(Double(hits) >= Double(samples.count) * minimum)
    }

    /// A 16:9 landscape frame, as the back camera gives it, with the card lying on a dark table.
    nonisolated static func cameraFrame(of render: CIImage, frameHeight: Double, cardHeight: Double, tilt: Double) -> CIImage? {
        let frame = CGRect(x: 0, y: 0, width: frameHeight * 16 / 9, height: frameHeight)
        let height = frame.height * cardHeight
        let width = height * render.extent.width / render.extent.height
        let center = CGPoint(x: frame.midX, y: frame.midY)
        // A trapezoid: the far edge narrower, the whole card a little turned.
        let shrink = width * tilt
        let points = [
            CGPoint(x: center.x - width / 2 + shrink, y: center.y + height / 2),
            CGPoint(x: center.x + width / 2 - shrink * 0.5, y: center.y + height / 2 - height * tilt * 0.3),
            CGPoint(x: center.x - width / 2, y: center.y - height / 2 + height * tilt * 0.2),
            CGPoint(x: center.x + width / 2, y: center.y - height / 2),
        ]
        let card = render.applyingFilter("CIPerspectiveTransform", parameters: [
            "inputTopLeft": CIVector(cgPoint: points[0]), "inputTopRight": CIVector(cgPoint: points[1]),
            "inputBottomLeft": CIVector(cgPoint: points[2]), "inputBottomRight": CIVector(cgPoint: points[3]),
        ])
        let table = CIImage(color: CIColor(red: 0.42, green: 0.36, blue: 0.3)).cropped(to: frame)
        let blurred = card.composited(over: table).applyingGaussianBlur(sigma: 0.8).cropped(to: frame)
        // Through JPEG, as compression artefacts are part of what OCR meets.
        let context = CIContext()
        guard let jpeg = context.jpegRepresentation(of: blurred, colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!,
                                                    options: [CIImageRepresentationOption(rawValue: kCGImageDestinationLossyCompressionQuality as String): 0.7]) else { return nil }
        return CIImage(data: jpeg)
    }

    private func percent(_ part: Int, _ whole: Int) -> String {
        (Double(part) / Double(max(whole, 1))).formatted(.percent.precision(.fractionLength(0)))
    }
}
