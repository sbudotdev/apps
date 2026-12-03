/// The impostor draw and the first speaker: fair, never predictable, declared on screen.
nonisolated enum Draw {
    /// Rounds since each player was last impostor, by name.
    typealias History = [String: Int]

    /// 1 to a third of the players, never zero.
    static func maxImpostors(players: Int) -> Int { max(1, players / 3) }

    /// `count` different players, each weighted by the rounds since they were last impostor plus one:
    /// whoever just played impostor is less likely to again, but never excluded. A name the history
    /// does not know counts as long ago.
    static func impostors(among players: [String], count: Int, history: History, using rng: inout some RandomNumberGenerator) -> Set<String> {
        var pool = players.map { ($0, Double((history[$0] ?? players.count) + 1)) }
        var picked: Set<String> = []
        while picked.count < min(count, players.count) {
            var target = Double.random(in: 0..<pool.reduce(0) { $0 + $1.1 }, using: &rng)
            let index = pool.firstIndex { target -= $0.1; return target < 0 } ?? pool.count - 1
            picked.insert(pool.remove(at: index).0)
        }
        return picked
    }

    /// The impostors start again from zero; everyone else is one round further away.
    static func record(impostors: Set<String>, players: [String], in history: History) -> History {
        var history = history
        for name in players {
            history[name] = impostors.contains(name) ? 0 : (history[name] ?? players.count) + 1
        }
        return history
    }

    /// Uniform among all players, impostors included: the app says it was drawn at random.
    static func firstSpeaker(players: Int, using rng: inout some RandomNumberGenerator) -> Int {
        Int.random(in: 0..<players, using: &rng)
    }
}
