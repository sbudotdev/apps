import Foundation

/// A sine at one frequency, full scale, rising from silence over `attack` so it starts without a click.
nonisolated struct ToneGenerator: SampleSource {
    static let attack = 0.05

    private let step: Double
    private let attackFrames: Int
    private var phase = 0.0
    private var frame = 0

    init(frequency: Double, sampleRate: Double) {
        step = 2 * .pi * frequency / sampleRate
        attackFrames = max(1, Int(Self.attack * sampleRate))
    }

    mutating func next() -> Float {
        let gain = Double(frame) / Double(attackFrames)
        if frame < attackFrames { frame += 1 }
        let sample = sin(phase) * gain
        phase += step
        if phase >= 2 * .pi { phase -= 2 * .pi }
        return Float(sample)
    }
}
