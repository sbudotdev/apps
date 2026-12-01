import Foundation
import Testing
@testable import SbuNoise

struct WaterEjectModelTests {
    /// What the model asked of the audio, in order.
    @MainActor final class Audio {
        var calls: [String] = []
        var fails = false
    }

    private let start = Date(timeIntervalSince1970: 1_000_000)

    private func model(_ audio: Audio, duration: Duration = WaterEject.duration) -> WaterEjectModel {
        WaterEjectModel(duration: duration, now: { [start] in start }) {
            audio.calls.append("play")
            if audio.fails { throw CocoaError(.featureUnsupported) }
        } silence: {
            audio.calls.append("silence")
        }
    }

    @Test func theToneIsLowAndLastsHalfAMinute() {
        #expect(WaterEject.frequency == 165)
        #expect(WaterEject.duration == .seconds(30))
    }

    @Test func startPlaysUntilTheEnd() {
        let audio = Audio()
        let eject = model(audio)
        eject.start()
        #expect(audio.calls == ["play"])
        #expect(eject.state == .playing(until: start.addingTimeInterval(30)))
    }

    @Test func stopSilencesAndGoesBackToTheStart() {
        let audio = Audio()
        let eject = model(audio)
        eject.start()
        eject.stop()
        #expect(audio.calls == ["play", "silence"])
        #expect(eject.state == .idle)
    }

    @Test func stoppingWhenIdleDoesNothing() {
        let audio = Audio()
        let eject = model(audio)
        eject.stop()
        #expect(audio.calls.isEmpty)
        #expect(eject.state == .idle)
    }

    @Test func aToneThatCannotStartStaysIdle() {
        let audio = Audio()
        audio.fails = true
        let eject = model(audio)
        eject.start()
        #expect(eject.state == .idle)
    }

    @Test func theToneEndsByItselfAndSaysSo() async throws {
        let audio = Audio()
        let eject = model(audio, duration: .milliseconds(50))
        eject.start()
        try await Task.sleep(for: .milliseconds(400))
        #expect(audio.calls == ["play", "silence"])
        #expect(eject.state == .finished)
    }

    /// A stop before the end cancels it: the next tone is not cut short by the old one.
    @Test func aStoppedToneDoesNotEndTheNextOne() async throws {
        let audio = Audio()
        let eject = model(audio, duration: .milliseconds(200))
        eject.start()
        eject.stop()
        eject.start()
        try await Task.sleep(for: .milliseconds(100))
        #expect(eject.state != .finished)
        #expect(eject.state != .idle)
    }

    @Test(arguments: [
        (0.0, 30), (0.4, 30), (1.0, 29), (29.2, 1), (30.0, 0), (31.0, 0),
    ] as [(TimeInterval, Int)])
    func secondsLeftCountDownToZero(elapsed: TimeInterval, expected: Int) {
        let until = start.addingTimeInterval(30)
        #expect(WaterEject.secondsLeft(until: until, at: start.addingTimeInterval(elapsed)) == expected)
    }
}
