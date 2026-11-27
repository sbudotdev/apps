import UIKit

/// Decodes card pictures one at a time and keeps the last ones: a set's grid asks for fifteen at once, and
/// fifteen HEVC decodes in parallel choke the decoder (the simulator's for over a minute) where one by one
/// they take milliseconds. Coming back to a grid shows its cards at once.
actor ThumbnailDecoder {
    static let shared = ThumbnailDecoder()

    /// About 60 MB of 300 px pictures: a few screens of grid.
    private let limit = 120
    private var images: [String: UIImage] = [:]
    private var order: [String] = []

    func cached(_ id: String) -> UIImage? {
        images[id]
    }

    /// Decodes on the actor, so one picture at a time.
    func decode(_ id: String, data: Data?) -> UIImage? {
        if let image = images[id] { return image }
        guard !Task.isCancelled, let image = data.flatMap(UIImage.init(data:))?.preparingForDisplay() else { return nil }
        images[id] = image
        order.append(id)
        if order.count > limit { images[order.removeFirst()] = nil }
        return image
    }
}
