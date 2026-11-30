import Foundation
import Observation

/// The game in play, the players, the Record and today's daily result, saved on the device after every turn.
@Observable
final class GameStore {
    private(set) var match: Match?
    private(set) var record: Int
    /// The names of the last game, offered again for the next one.
    var playerNames: [String] {
        didSet { defaults.set(playerNames, forKey: Key.players) }
    }
    var language: PhraseLanguage {
        didSet { defaults.set(language.rawValue, forKey: Key.language) }
    }
    /// Whether the last confirmed attempt beat the Record: its full stop turns `.set`.
    private(set) var lastAttemptBeatRecord = false
    /// Set when an attempt beats a Record that already existed: the Closure shows it.
    var isShowingClosure = false

    private let defaults: UserDefaults
    let clips: URL

    init(defaults: UserDefaults = .standard, clips: URL = .cachesDirectory.appending(path: "Match", directoryHint: .isDirectory)) {
        self.defaults = defaults
        self.clips = clips
        record = defaults.integer(forKey: Key.record)
        playerNames = defaults.stringArray(forKey: Key.players) ?? []
        language = defaults.string(forKey: Key.language).flatMap(PhraseLanguage.init) ?? .deviceDefault
        match = defaults.data(forKey: Key.match).flatMap { try? JSONDecoder().decode(Match.self, from: $0) }
    }

    // MARK: Starting

    /// One name: the solo game; two to six: everyone is the Voice once. Empty names become «Giocatore N».
    func start(names: [String]) {
        let names = names.enumerated().map { index, name in
            let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? Self.defaultName(index) : trimmed
        }
        guard (1...Match.maxPlayers).contains(names.count) else { return }
        playerNames = names
        if names.count == 1 {
            begin(Match(solo: names[0], phrases: Array(language.phrases.shuffled().prefix(Match.soloRounds)), language: language))
        } else {
            begin(Match(party: names))
        }
    }

    func startDaily(on date: Date = .now) {
        guard dailyScore(on: date) == nil else { return }
        begin(Match(daily: playerNames.first ?? Self.defaultName(0), phrase: DailyPhrase.phrase(on: date, from: language.phrases), language: language))
        defaults.set(DailyPhrase.day(of: date), forKey: Key.dailyStarted)
    }

    /// Today's daily score once played; one attempt a day counts.
    func dailyScore(on date: Date = .now) -> Int? {
        defaults.string(forKey: Key.dailyDay) == DailyPhrase.day(of: date) ? defaults.integer(forKey: Key.dailyScore) : nil
    }

    // MARK: Playing

    func choosePhrase(_ phrase: String?) { update { $0.choosePhrase(phrase) } }

    /// A phrase from the list for the Voice, different from the current one.
    func randomPhrase() -> String {
        language.phrases.filter { $0 != match?.round.phrase }.randomElement()!
    }

    func confirmOriginal() { update { $0.confirmOriginal() } }

    func restartRound() { update { $0.restartRound() } }

    func setPhoneVoiceDefault(_ isDefault: Bool) { update { $0.isPhoneVoiceDefault = isDefault } }

    func confirmAttempt(score: Int, on date: Date = .now) {
        guard var match, case .turn = match.step else { return }
        lastAttemptBeatRecord = score > record
        if lastAttemptBeatRecord {
            isShowingClosure = record > 0 && !match.hasBeatenRecord
            match.hasBeatenRecord = true
            record = score
            defaults.set(record, forKey: Key.record)
        }
        if match.kind == .daily {
            defaults.set(defaults.string(forKey: Key.dailyStarted) ?? DailyPhrase.day(of: date), forKey: Key.dailyDay)
            defaults.set(score, forKey: Key.dailyScore)
        }
        match.confirmAttempt(score: score)
        save(match)
    }

    func next() {
        lastAttemptBeatRecord = false
        update { $0.next() }
    }

    /// Leaves the game, finished or not.
    func endMatch() {
        save(nil)
        try? FileManager.default.removeItem(at: clips)
    }

    func resetRecord() {
        record = 0
        defaults.set(0, forKey: Key.record)
    }

    // MARK: Clips

    /// The original of the current round: the Voice's recording or the phone's reading.
    var originalURL: URL? { match.map { clips.appending(path: "round-\($0.roundIndex)-original.caf") } }

    /// A player's imitation in the current round, as recorded.
    func imitationURL(player: Int) -> URL? { match.map { clips.appending(path: "round-\($0.roundIndex)-\(player).caf") } }

    // MARK: Private

    private func begin(_ match: Match) {
        try? FileManager.default.removeItem(at: clips)
        try? FileManager.default.createDirectory(at: clips, withIntermediateDirectories: true)
        lastAttemptBeatRecord = false
        save(match)
    }

    private func update(_ change: (inout Match) -> Void) {
        guard var match else { return }
        change(&match)
        save(match)
    }

    private func save(_ match: Match?) {
        self.match = match
        defaults.set(match.flatMap { try? JSONEncoder().encode($0) }, forKey: Key.match)
    }

    static func defaultName(_ index: Int) -> String {
        String(localized: "Giocatore \(index + 1)")
    }

    private enum Key {
        static let match = "match"
        static let record = "record"
        static let players = "players"
        static let language = "phraseLanguage"
        static let dailyStarted = "daily.started"
        static let dailyDay = "daily.day"
        static let dailyScore = "daily.score"
    }
}
