import Accelerate
import CoreImage
import Vision

/// Every catalog card's feature print, in one matrix, for the nearest-illustration search.
nonisolated struct PrintIndex: Sendable {
    let ids: [String]
    /// `ids.count` rows of `dimension` floats.
    let matrix: [Float]
    let dimension: Int

    init(_ prints: [(id: String, print: [Float])]) {
        let dimension = prints.first?.print.count ?? 0
        let usable = prints.filter { $0.print.count == dimension && dimension > 0 }
        ids = usable.map(\.id)
        matrix = usable.flatMap(\.print)
        self.dimension = dimension
    }

    /// The closest cards to `print`, nearest first, with their Euclidean distance.
    func nearest(to print: [Float], count: Int = 3) -> [(id: String, distance: Float)] {
        guard print.count == dimension, dimension > 0 else { return [] }
        var distances = [Float](repeating: 0, count: ids.count)
        matrix.withUnsafeBufferPointer { rows in
            for row in ids.indices {
                var squared: Float = 0
                vDSP_distancesq(rows.baseAddress! + row * dimension, 1, print, 1, &squared, vDSP_Length(dimension))
                distances[row] = squared.squareRoot()
            }
        }
        return distances.indices.sorted { distances[$0] < distances[$1] }.prefix(count).map { (ids[$0], distances[$0]) }
    }

    /// The Vision feature print of a picture, the revision the catalog's prints are made with.
    /// - Parameter region: In Vision's coordinates (normalized, origin bottom left); the whole picture by default.
    static func featurePrint(of image: CGImage, region: CGRect = CGRect(x: 0, y: 0, width: 1, height: 1)) -> [Float]? {
        let request = VNGenerateImageFeaturePrintRequest()
        // Must match Tools/cards/featureprints.swift: prints from different revisions do not compare.
        request.revision = VNGenerateImageFeaturePrintRequestRevision2
        request.imageCropAndScaleOption = .scaleFill
        request.regionOfInterest = region
        guard (try? VNImageRequestHandler(cgImage: image).perform([request])) != nil,
              let observation = request.results?.first, observation.elementType == .float else { return nil }
        return observation.data.withUnsafeBytes { Array($0.bindMemory(to: Float.self)) }
    }

    /// A pack's art window as Vision's region of interest.
    static func visionRegion(_ topLeftRect: CGRect) -> CGRect {
        CGRect(x: topLeftRect.minX, y: 1 - topLeftRect.maxY, width: topLeftRect.width, height: topLeftRect.height)
    }
}
