import CoreGraphics

/// Turns a picture into what the scan compares. `VisionDescriber` is the real one.
nonisolated protocol ImageDescribing: Sendable {
    /// `nil` when the picture cannot be described.
    func analysis(of image: CGImage) -> ImageAnalysis?
}
