import Accelerate

/// Log-mel spectrum of 16 kHz audio: 25 ms windows, 10 ms hop, 26 mel bands up to 8 kHz.
/// Each band is normalised to zero mean and unit variance over the clip, so the voice's timbre and the
/// microphone count less than the pronunciation. On test voices this separated phrases better than MFCCs.
nonisolated struct LogMel {
    static let sampleRate = 16_000.0
    static let window = 400
    static let hop = 160
    static let fftSize = 512
    static let bands = 26

    private let hann = vDSP.window(ofType: Float.self, usingSequence: .hanningDenormalized, count: window, isHalfWindow: false)
    private let filters = melFilters()
    private let dft = try! vDSP.DiscreteFourierTransform(count: fftSize, direction: .forward, transformType: .complexComplex, ofType: Float.self)

    /// One row of 26 values per frame; empty when the clip is shorter than a window.
    func features(of clip: AudioClip) -> [[Float]] {
        let samples = clip.resampled(to: Self.sampleRate).samples
        guard samples.count >= Self.window else { return [] }
        let padding = [Float](repeating: 0, count: Self.fftSize - Self.window)
        let zeros = [Float](repeating: 0, count: Self.fftSize)
        let rows = stride(from: 0, through: samples.count - Self.window, by: Self.hop).map { start in
            let frame = vDSP.multiply(Array(samples[start..<start + Self.window]), hann) + padding
            let (real, imaginary) = dft.transform(real: frame, imaginary: zeros)
            let power = (0...Self.fftSize / 2).map { real[$0] * real[$0] + imaginary[$0] * imaginary[$0] }
            return filters.map { log(vDSP.dot($0, power) + 1e-6) }
        }
        let count = Float(rows.count)
        let means = (0..<Self.bands).map { band in rows.reduce(0) { $0 + $1[band] } / count }
        let deviations = (0..<Self.bands).map { band in
            max((rows.reduce(0) { $0 + ($1[band] - means[band]) * ($1[band] - means[band]) } / count).squareRoot(), 1e-3)
        }
        return rows.map { row in (0..<Self.bands).map { (row[$0] - means[$0]) / deviations[$0] } }
    }

    /// Triangular filters on the mel scale from 20 Hz to 8 kHz, one per band, over the 257 power bins.
    private static func melFilters() -> [[Float]] {
        func mel(_ hz: Double) -> Double { 2595 * log10(1 + hz / 700) }
        func hz(_ mel: Double) -> Double { 700 * (pow(10, mel / 2595) - 1) }
        let low = mel(20), high = mel(sampleRate / 2)
        let edges = (0...bands + 1).map { hz(low + (high - low) * Double($0) / Double(bands + 1)) * Double(fftSize) / sampleRate }
        return (0..<bands).map { band in
            (0...fftSize / 2).map { bin in
                let x = Double(bin)
                let rise = (x - edges[band]) / (edges[band + 1] - edges[band])
                let fall = (edges[band + 2] - x) / (edges[band + 2] - edges[band + 1])
                return Float(max(0, min(rise, fall)))
            }
        }
    }
}
