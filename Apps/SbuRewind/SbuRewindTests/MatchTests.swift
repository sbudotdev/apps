import Foundation
import Testing
@testable import SbuRewind

struct MatchTests {
    @Test func aPartyGivesEveryoneOneRoundAsTheVoice() {
        var match = Match(party: ["Anna", "Bruno", "Carla"])
        #expect(match.rounds.map(\.voice) == [0, 1, 2])
        #expect(match.step == .voice)
        #expect(match.imitators == [1, 2])

        match.confirmOriginal()
        #expect(match.step == .turn(player: 1))
        match.confirmAttempt(score: 40)
        #expect(match.step == .reveal(player: 1))
        match.next()
        #expect(match.step == .turn(player: 2))
        match.confirmAttempt(score: 70)
        match.next()

        #expect(match.roundIndex == 1)
        #expect(match.step == .voice)
        #expect(match.imitators == [0, 2])
    }

    @Test func theVoiceScoresNothingInTheirRound() {
        var match = Match(party: ["Anna", "Bruno"])
        play(&match, scores: [50, 80])
        #expect(match.step == .finished)
        // Round 1: Anna is the Voice, Bruno scores 50. Round 2: Bruno is the Voice, Anna scores 80.
        #expect(match.totals == [80, 50])
        #expect(match.ranking == [0, 1])
    }

    @Test func tiesKeepTheOrderOfPlay() {
        var match = Match(party: ["Anna", "Bruno"])
        play(&match, scores: [60, 60])
        #expect(match.ranking == [0, 1])
    }

    @Test func aSoloGameHasThePhoneAsTheVoice() {
        var match = Match(solo: "Giocatore 1", phrases: ["a", "b", "c", "d", "e"], language: .english)
        #expect(match.isPhoneVoice)
        #expect(match.step == .turn(player: 0))
        for score in [10, 20, 30, 40, 50] {
            match.confirmAttempt(score: score)
            match.next()
        }
        #expect(match.step == .finished)
        #expect(match.totals == [150])
    }

    @Test func theDailyGameIsOneAttempt() {
        var match = Match(daily: "Giocatore 1", phrase: "Tigre contro tigre.", language: .italian)
        #expect(match.round.phrase == "Tigre contro tigre.")
        match.confirmAttempt(score: 82)
        match.next()
        #expect(match.step == .finished)
    }

    @Test func theVoiceCanPickAPhraseOrSayTheirOwn() {
        var match = Match(party: ["Anna", "Bruno"])
        match.choosePhrase("Tigre contro tigre.")
        #expect(match.round.phrase == "Tigre contro tigre.")
        match.choosePhrase(nil)
        #expect(match.round.phrase == nil)
    }

    @Test func stepsOutOfOrderAreIgnored() {
        var match = Match(party: ["Anna", "Bruno"])
        match.confirmAttempt(score: 99)
        match.next()
        #expect(match.step == .voice)
        #expect(match.totals == [0, 0])
    }

    @Test func aLostOriginalSendsTheRoundBackToTheVoiceKeepingTheScores() {
        var match = Match(party: ["Anna", "Bruno", "Carla"])
        match.confirmOriginal()
        match.confirmAttempt(score: 40)
        match.next()
        match.restartRound()
        #expect(match.step == .voice)
        #expect(match.totals == [0, 40, 0])

        // Bruno already played: after the new original it is Carla's turn, and Bruno keeps his 40.
        match.confirmOriginal()
        #expect(match.step == .turn(player: 2))
        #expect(match.totals == [0, 40, 0])
    }

    @Test func aLostOriginalAfterEveryoneScoredMovesToTheNextRound() {
        var match = Match(party: ["Anna", "Bruno"])
        match.confirmOriginal()
        match.confirmAttempt(score: 40)
        match.restartRound()
        match.confirmOriginal()
        #expect(match.roundIndex == 1)
        #expect(match.step == .voice)
        #expect(match.totals == [0, 40])
    }

    @Test func thePhoneReadsInTheLanguageTheGameStartedWith() {
        #expect(Match(solo: "A", phrases: ["a"], language: .english).language == .english)
        #expect(Match(party: ["A", "B"]).language == nil)
    }

    @Test func aMatchSurvivesARelaunch() throws {
        var match = Match(party: ["Anna", "Bruno"])
        match.confirmOriginal()
        match.confirmAttempt(score: 33)
        let data = try JSONEncoder().encode(match)
        #expect(try JSONDecoder().decode(Match.self, from: data) == match)
    }

    private func play(_ match: inout Match, scores: [Int]) {
        var remaining = scores[...]
        while match.step != .finished {
            switch match.step {
            case .voice: match.confirmOriginal()
            case .turn: match.confirmAttempt(score: remaining.popFirst() ?? 0)
            case .reveal: match.next()
            case .finished: break
            }
        }
    }
}
