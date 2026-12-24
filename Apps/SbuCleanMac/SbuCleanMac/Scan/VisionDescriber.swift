import CoreGraphics

/// Vision feature print and sharpness, with the analyzer of Sbu Clean.
nonisolated struct VisionDescriber: ImageDescribing {
    func analysis(of image: CGImage) -> ImageAnalysis? {
        ImageAnalyzer.analyze(image)
    }
}
