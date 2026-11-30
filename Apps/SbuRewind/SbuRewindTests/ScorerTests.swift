import Testing
@testable import SbuRewind

/// The score on synthetic voices. The thresholds in `Scorer` come from these numbers; real voices are checked on the phone.
struct ScorerTests {
    let scorer = Scorer()

    @Test func thePhraseItselfReversedScores100() throws {
        let original = try Fixture.clip("trentini-alice")
        #expect(try scorer.score(original: original, imitation: original.reversed) == 100)
    }

    @Test func silenceDoesNotCount() throws {
        let original = try Fixture.clip("trentini-alice")
        let silence = AudioClip(samples: [Float](repeating: 0, count: 32_000), sampleRate: 16_000)
        #expect(throws: Scorer.Failure.empty) { try scorer.score(original: original, imitation: silence) }
    }

    @Test func lessThanHalfASecondOfVoiceDoesNotCount() throws {
        let original = try Fixture.clip("trentini-alice")
        let short = AudioClip(samples: Array(original.trimmingSilence().samples.prefix(4_000)), sampleRate: original.sampleRate)
        #expect(throws: Scorer.Failure.empty) { try scorer.score(original: original, imitation: short) }
    }

    @Test func sayingThePhraseForwardsScores0() throws {
        let original = try Fixture.clip("trentini-alice")
        #expect(try scorer.score(original: original, imitation: original) == 0)
        #expect(try scorer.score(original: original, imitation: Fixture.clip("trentini-eddy")) == 0)
    }

    @Test func aSlowerImitationScoresHigh() throws {
        let original = try Fixture.clip("trentini-alice")
        #expect(try scorer.score(original: original, imitation: Fixture.clip("trentini-alice-lento").reversed) >= 90)
    }

    @Test func anotherPhraseScoresLow() throws {
        let original = try Fixture.clip("trentini-alice")
        #expect(try scorer.score(original: original, imitation: Fixture.clip("capra-alice").reversed) < 30)
    }

    @Test(arguments: ["alice", "eddy", "flo"], ["trentini", "capra"])
    func anotherVoiceScoresHigherOnTheSamePhraseThanOnAnotherOne(voice: String, phrase: String) throws {
        let other = phrase == "trentini" ? "capra" : "trentini"
        let original = try Fixture.clip("\(phrase)-\(voice)")
        for imitator in ["alice", "eddy", "flo"] where imitator != voice {
            let same = try scorer.score(original: original, imitation: Fixture.clip("\(phrase)-\(imitator)").reversed)
            let different = try scorer.score(original: original, imitation: Fixture.clip("\(other)-\(imitator)").reversed)
            #expect(same > different, "\(voice) → \(imitator)")
        }
    }

    @Test(arguments: [(Float(0), 100), (0.35, 100), (0.65, 50), (0.95, 0), (2, 0), (.infinity, 0)])
    func theRatioMapsLinearlyBetweenTheThresholds(ratio: Float, score: Int) {
        #expect(Scorer.score(forRatio: ratio) == score)
    }
}
