import Testing
@testable import SbuIntruso

struct DrawTests {
    let players = ["Anna", "Bea", "Carlo", "Dario", "Elena"]

    @Test(arguments: [(3, 1), (5, 1), (6, 2), (9, 3), (20, 6)])
    func impostorsAreAtMostAThirdOfThePlayers(count: Int, maximum: Int) {
        #expect(Draw.maxImpostors(players: count) == maximum)
    }

    @Test func picksTheRequestedNumberOfDifferentImpostors() {
        var rng = SeededGenerator(seed: 1)
        let picked = Draw.impostors(among: Array(repeating: "x", count: 9).enumerated().map { "P\($0.offset)" }, count: 3, history: [:], using: &rng)
        #expect(picked.count == 3)
    }

    @Test func theLastImpostorCanStillBePicked() {
        var rng = SeededGenerator(seed: 7)
        var history = Draw.History()
        var sawRepeat = false
        var last: Set<String> = []
        for _ in 0..<2000 {
            let picked = Draw.impostors(among: players, count: 1, history: history, using: &rng)
            if picked == last { sawRepeat = true }
            last = picked
            history = Draw.record(impostors: picked, players: players, in: history)
        }
        #expect(sawRepeat)
    }

    /// Over many rounds everyone is impostor about as often, and the same player twice in a row is
    /// rarer than with a plain uniform draw (1 in 5).
    @Test func theDrawIsFairAndRarelyRepeats() {
        var rng = SeededGenerator(seed: 42)
        var history = Draw.History()
        var counts: [String: Int] = [:]
        var repeats = 0
        var last: Set<String> = []
        let rounds = 10_000
        for _ in 0..<rounds {
            let picked = Draw.impostors(among: players, count: 1, history: history, using: &rng)
            if picked == last { repeats += 1 }
            last = picked
            for name in picked { counts[name, default: 0] += 1 }
            history = Draw.record(impostors: picked, players: players, in: history)
        }
        for name in players {
            let share = Double(counts[name, default: 0]) / Double(rounds)
            #expect(abs(share - 0.2) < 0.02, "\(name): \(share)")
        }
        #expect(Double(repeats) / Double(rounds) < 0.1)
    }

    @Test func theFirstSpeakerIsUniformAmongAllPlayers() {
        var rng = SeededGenerator(seed: 3)
        var counts = [Int](repeating: 0, count: 5)
        for _ in 0..<10_000 { counts[Draw.firstSpeaker(players: 5, using: &rng)] += 1 }
        for count in counts { #expect(abs(Double(count) / 10_000 - 0.2) < 0.02) }
    }

    @Test func recordingResetsTheImpostorsAndAgesTheOthers() {
        let history = Draw.record(impostors: ["Bea"], players: ["Anna", "Bea"], in: ["Anna": 2, "Bea": 5])
        #expect(history == ["Anna": 3, "Bea": 0])
    }
}
