import Testing
@testable import SbuIntruso

struct RoundTests {
    let word = Word(word: "lasagna", hint: "strati")

    private func round(impostors: Set<Int> = [1], showsHint: Bool = true) -> Round {
        Round(players: ["Anna", "Bea", "Carlo"], impostors: impostors, secret: .word(word, showsHint: showsHint), firstSpeaker: 2)
    }

    @Test func eachPlayerSeesTheirRoleInListOrderThenTheDiscussionStarts() {
        var round = round()
        #expect(round.step == .handOff(player: 0))
        #expect(round.role(of: 0) == .crew("lasagna"))
        #expect(round.role(of: 1) == .impostor(hint: "strati"))
        round.passPhone()
        round.passPhone()
        #expect(round.step == .handOff(player: 2))
        round.passPhone()
        #expect(round.step == .discussion)
    }

    @Test func theHintIsHiddenWhenTurnedOff() {
        #expect(round(showsHint: false).role(of: 1) == .impostor(hint: nil))
    }

    @Test func questionModeGivesTheImpostorTheOtherQuestion() {
        let pair = QuestionPair(id: "q1", crew: "Quante ore dormi?", impostor: "Quanti caffè bevi?")
        let round = Round(players: ["Anna", "Bea", "Carlo"], impostors: [0], secret: .question(pair), firstSpeaker: 0)
        #expect(round.role(of: 0) == .crew("Quanti caffè bevi?"))
        #expect(round.role(of: 1) == .crew("Quante ore dormi?"))
    }

    @Test func catchingTheImpostorOpensTheirGuess() {
        var round = round()
        round.vote(accused: 1)
        #expect(round.step == .guess)
        round.guess(isRight: false)
        #expect(round.step == .reveal(.crewWins))
    }

    @Test func aRightGuessStealsTheRound() {
        var round = round()
        round.vote(accused: 1)
        round.guess(isRight: true)
        #expect(round.step == .reveal(.impostorGuessed))
    }

    @Test func accusingTheWrongPlayerLetsTheImpostorWin() {
        var round = round()
        round.vote(accused: 0)
        #expect(round.step == .reveal(.impostorEscaped))
    }

    @Test func inQuestionModeThereIsNoGuess() {
        let pair = QuestionPair(id: "q1", crew: "a?", impostor: "b?")
        var round = Round(players: ["Anna", "Bea", "Carlo"], impostors: [0], secret: .question(pair), firstSpeaker: 0)
        round.vote(accused: 0)
        #expect(round.step == .reveal(.crewWins))
    }
}
