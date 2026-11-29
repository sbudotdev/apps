import Testing
@testable import SbuNoise

struct ToneGeneratorTests {
    private func samples(_ generator: inout ToneGenerator, count: Int) -> [Float] {
        (0..<count).map { _ in generator.next() }
    }

    /// A second of samples crosses zero upwards once per period: the tone is at its frequency.
    @Test(arguments: [44_100.0, 48_000.0])
    func playsAtItsFrequency(sampleRate: Double) {
        var generator = ToneGenerator(frequency: 165, sampleRate: sampleRate)
        let x = samples(&generator, count: Int(sampleRate))
        let upward = zip(x, x.dropFirst()).filter { $0 < 0 && $1 >= 0 }.count
        #expect(abs(upward - 165) <= 1)
    }

    /// Full scale after the attack, never past it: as loud as the speaker allows, no clipping.
    @Test func reachesFullScaleWithoutClipping() {
        var generator = ToneGenerator(frequency: 165, sampleRate: 48_000)
        let x = samples(&generator, count: 48_000)
        #expect(x.allSatisfy { (-1...1).contains($0) })
        #expect(x.suffix(24_000).max()! > 0.99)
    }

    /// The tone rises from silence over the attack, so it starts without a click.
    @Test func startsFromSilence() {
        var generator = ToneGenerator(frequency: 165, sampleRate: 48_000)
        let x = samples(&generator, count: 4_800)
        #expect(abs(x[0]) < 0.001)
        #expect(x.prefix(48).map(abs).max()! < 0.05)
        #expect(x.suffix(480).map(abs).max()! > 0.9)
    }
}
