/// One round on one phone: hand-off and role for each player in order, discussion, vote, impostor's guess, reveal.
nonisolated struct Round: Equatable, Sendable {
    enum Secret: Equatable, Sendable {
        case word(Word, showsHint: Bool)
        case question(QuestionPair)
    }

    enum Role: Equatable, Sendable {
        /// The word, or in question mode the question this player answers.
        case crew(String)
        case impostor(hint: String?)
    }

    enum Outcome: Equatable, Sendable {
        /// The impostor was caught and missed the word: the group wins.
        case crewWins
        /// The impostor was caught but guessed the word.
        case impostorGuessed
        /// The group accused someone else.
        case impostorEscaped
    }

    enum Step: Equatable, Sendable {
        case handOff(player: Int)
        case discussion
        case vote
        /// The caught impostor says a word aloud; the group taps right or wrong.
        case guess
        case reveal(Outcome)
    }

    let players: [String]
    let impostors: Set<Int>
    let secret: Secret
    let firstSpeaker: Int
    private(set) var step: Step = .handOff(player: 0)
    private(set) var accused: Int?

    init(players: [String], impostors: Set<Int>, secret: Secret, firstSpeaker: Int) {
        self.players = players
        self.impostors = impostors
        self.secret = secret
        self.firstSpeaker = firstSpeaker
    }

    func role(of player: Int) -> Role {
        switch secret {
        case .word(let word, let showsHint):
            impostors.contains(player) ? .impostor(hint: showsHint ? word.hint : nil) : .crew(word.word)
        case .question(let pair):
            .crew(impostors.contains(player) ? pair.impostor : pair.crew)
        }
    }

    /// The current player has seen their role: on to the next, or to the discussion after the last.
    mutating func passPhone() {
        guard case .handOff(let player) = step else { return }
        step = player + 1 < players.count ? .handOff(player: player + 1) : .discussion
    }

    mutating func startVote() {
        if step == .discussion { step = .vote }
    }

    mutating func vote(accused player: Int) {
        accused = player
        guard impostors.contains(player) else { return step = .reveal(.impostorEscaped) }
        if case .word = secret { step = .guess } else { step = .reveal(.crewWins) }
    }

    mutating func guess(isRight: Bool) {
        guard step == .guess else { return }
        step = .reveal(isRight ? .impostorGuessed : .crewWins)
    }
}
