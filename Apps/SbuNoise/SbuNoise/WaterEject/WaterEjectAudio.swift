/// The tone on its own engine, so it never touches the player's layers.
final class WaterEjectAudio {
    private static let layerID = "water"
    /// Created on the first tone: the sheet makes this object on every redraw.
    private lazy var engine = SoundEngine()
    private var release: Task<Void, Never>?

    func play() throws {
        release?.cancel()
        release = nil
        engine.replaceAll()
        engine.outputVolume = 1
        try engine.addTone(frequency: WaterEject.frequency, id: Self.layerID)
    }

    /// Fades out in a moment instead of cutting the wave, which would click.
    func silence() {
        let engine = engine
        release = Task {
            await engine.fadeOutput(to: 0, over: .milliseconds(150))
            guard !Task.isCancelled else { return }
            engine.removeAll()
            engine.outputVolume = 1
        }
    }
}
