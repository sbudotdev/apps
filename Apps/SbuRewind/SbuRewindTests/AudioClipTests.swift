import Foundation
import Testing
@testable import SbuRewind

struct AudioClipTests {
    @Test func reversingPlaysTheSamplesBackwards() {
        let clip = AudioClip(samples: [1, 2, 3], sampleRate: 8)
        #expect(clip.reversed.samples == [3, 2, 1])
        #expect(clip.reversed.reversed == clip)
    }

    @Test func trimmingDropsTheQuietHeadAndTail() {
        let rate = 1_000.0
        let quiet = [Float](repeating: 0.0001, count: 200)
        let loud = (0..<300).map { Float(sin(Double($0))) * 0.5 }
        let trimmed = AudioClip(samples: quiet + loud + quiet, sampleRate: rate).trimmingSilence()
        #expect(abs(trimmed.duration - 0.3) < 0.02)
    }

    @Test func silenceTrimsToNothing() {
        let silence = AudioClip(samples: [Float](repeating: 0, count: 16_000), sampleRate: 16_000)
        #expect(silence.trimmingSilence().samples.isEmpty)
    }

    @Test func resamplingKeepsTheDuration() {
        let clip = AudioClip(samples: [Float](repeating: 0.1, count: 44_100), sampleRate: 44_100)
        let resampled = clip.resampled(to: 16_000)
        #expect(resampled.sampleRate == 16_000)
        #expect(abs(resampled.duration - 1) < 0.001)
    }

    @Test func writingAndReadingKeepsTheClip() throws {
        let url = URL.temporaryDirectory.appending(path: "\(UUID()).m4a")
        defer { try? FileManager.default.removeItem(at: url) }
        let original = try Fixture.clip("capra-alice")
        try original.write(to: url)
        let read = try AudioClip(contentsOf: url)
        #expect(abs(read.duration - original.duration) < 0.1)
    }
}
