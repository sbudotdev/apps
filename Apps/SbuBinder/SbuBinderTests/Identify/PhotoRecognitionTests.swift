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

    private func percent(_ part: Int, _ whole: Int) -> String {
        (Double(part) / Double(max(whole, 1))).formatted(.percent.precision(.fractionLength(0)))
    }
}
