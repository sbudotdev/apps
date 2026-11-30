/// One game, from the first Voice to the ranking.
///
/// With two or more players each one is the Voice once: they record a phrase and the others imitate it backwards.
/// Alone, the phone reads five phrases from the list; in the daily game it reads today's phrase once.
/// The Voice scores nothing in their own round: they know the phrase forwards.
nonisolated struct Match: Codable, Equatable, Sendable {
    enum Kind: String, Codable, Sendable {
        case party, solo, daily
    }

    enum Step: Codable, Equatable, Sendable {
        /// The Voice records the original.
        case voice
        /// A player listens backwards and records the imitation.
        case turn(player: Int)
        /// The player hears how close they came and sees the score.
        case reveal(player: Int)
        case finished
    }

    struct Round: Codable, Equatable, Sendable {
        /// The player who records the original; `nil` when the phone reads it.
        var voice: Int?
        /// The text of the original, when it comes from the list: always with the phone, on request with a Voice.
        var phrase: String?
        /// The confirmed score of each imitator, by player index.
        var scores: [Int: Int] = [:]
    }

    static let maxPlayers = 6
    static let soloRounds = 5

    let kind: Kind
    let players: [String]
    private(set) var rounds: [Round]
    private(set) var roundIndex = 0
    private(set) var step: Step
    /// Whether an attempt in this game already beat the Record: the Closure plays once a game.
    var hasBeatenRecord = false
    /// The language the phone reads in, fixed when the game starts: changing it in settings mid-game
    /// would read the phrases with the wrong voice. `nil` in a party, where the players say the phrases.
    let language: PhraseLanguage?
    /// False when the language's default voice was missing and another one read the phrases:
    /// the daily score is then not comparable with other phones.
    var isPhoneVoiceDefault = true

    /// A game where everyone is the Voice once. Needs from 2 to 6 players.
    init(party players: [String]) {
        precondition((2...Self.maxPlayers).contains(players.count))
        kind = .party
        language = nil
        self.players = players
        rounds = players.indices.map { Round(voice: $0) }
        step = .voice
    }

    /// A game alone: the phone reads each phrase.
    init(solo player: String, phrases: [String], language: PhraseLanguage) {
        self.init(kind: .solo, player: player, phrases: phrases, language: language)
    }

    /// Today's phrase, read by the phone, one attempt.
    init(daily player: String, phrase: String, language: PhraseLanguage) {
        self.init(kind: .daily, player: player, phrases: [phrase], language: language)
    }

    private init(kind: Kind, player: String, phrases: [String], language: PhraseLanguage) {
        precondition(!phrases.isEmpty)
        self.kind = kind
        self.language = language
        players = [player]
        rounds = phrases.map { Round(voice: nil, phrase: $0) }
        step = .turn(player: 0)
    }

    var round: Round { rounds[roundIndex] }

    /// Whether the phone reads the original of the current round.
    var isPhoneVoice: Bool { round.voice == nil }

    /// The players who imitate in the current round, in order.
    var imitators: [Int] { players.indices.filter { $0 != round.voice } }

    /// The Voice picks a phrase from the list, or `nil` to say one of their own.
    mutating func choosePhrase(_ phrase: String?) {
        guard step == .voice else { return }
        rounds[roundIndex].phrase = phrase
    }

    /// The Voice has recorded the original: the turn of the first imitator who has not scored yet in this round.
    /// When everyone already has (the original was recorded again after a lost clip), the round is over.
    mutating func confirmOriginal() {
        guard step == .voice else { return }
        if let player = imitators.first(where: { round.scores[$0] == nil }) {
            step = .turn(player: player)
        } else {
            step = .reveal(player: imitators[imitators.count - 1])
            next()
        }
    }

    /// The imitation is confirmed with its score: the reveal.
    mutating func confirmAttempt(score: Int) {
        guard case let .turn(player) = step else { return }
        rounds[roundIndex].scores[player] = score
        step = .reveal(player: player)
    }

    /// After the reveal: the next imitator, the next round, or the end.
    mutating func next() {
        guard case let .reveal(player) = step else { return }
        let order = imitators
        if let index = order.firstIndex(of: player), index + 1 < order.count {
            step = .turn(player: order[index + 1])
        } else if roundIndex + 1 < rounds.count {
            roundIndex += 1
            step = round.voice == nil ? .turn(player: imitators[0]) : .voice
        } else {
            step = .finished
        }
    }

    /// The Voice's clip is gone (the system cleared the caches): they record it again; the scores stay.
    /// When every imitator already scored, there is nothing left to imitate: the round ends instead.
    mutating func restartRound() {
        guard round.voice != nil, step != .finished else { return }
        if imitators.allSatisfy({ round.scores[$0] != nil }) {
            step = .reveal(player: imitators[imitators.count - 1])
            next()
        } else {
            step = .voice
        }
    }

    /// The sum of each player's scores, by player index.
    var totals: [Int] {
        players.indices.map { player in rounds.reduce(0) { $0 + ($1.scores[player] ?? 0) } }
    }

    /// Player indices from the highest total down; ties keep the order of play.
    var ranking: [Int] {
        let totals = totals
        return players.indices.sorted { totals[$0] > totals[$1] }
    }
}
