import Foundation
import Observation

/// The table, its settings, saved groups and custom categories, and the round in play.
/// Saved to one JSON file after every change.
@Observable
final class GameStore {
    static let minPlayers = 3
    static let maxPlayers = 20

    enum AddResult: Equatable {
        case added, empty, duplicate, full
    }

    enum DealProblem: Equatable {
        case fewPlayers, noCategory
    }

    var state: SavedState {
        didSet {
            if state.language != library.language { library = Library(language: state.language) }
            save()
        }
    }

    private(set) var round: Round?
    private(set) var library: Library
    private let file: URL

    init(file: URL = .applicationSupportDirectory.appending(path: "intruso.json")) {
        self.file = file
        let saved = (try? Data(contentsOf: file)).flatMap { try? JSONDecoder().decode(SavedState.self, from: $0) } ?? SavedState()
        state = saved
        library = Library(language: saved.language)
    }

    // MARK: Players

    func addPlayer(_ name: String) -> AddResult {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return .empty }
        guard state.players.count < Self.maxPlayers else { return .full }
        guard !state.players.contains(where: { $0.caseInsensitiveCompare(name) == .orderedSame }) else { return .duplicate }
        state.players.append(name)
        return .added
    }

    func removePlayers(at offsets: IndexSet) {
        state.players.remove(atOffsets: offsets)
        state.settings.impostors = min(state.settings.impostors, Draw.maxImpostors(players: state.players.count))
    }

    func movePlayers(from offsets: IndexSet, to destination: Int) {
        state.players.move(fromOffsets: offsets, toOffset: destination)
    }

    // MARK: Rounds

    /// Why «Distribuisci» is off, or `nil` when a round can start.
    var dealProblem: DealProblem? {
        if state.players.count < Self.minPlayers { return .fewPlayers }
        if state.settings.mode == .word && selectedWordDecks.isEmpty { return .noCategory }
        return nil
    }

    /// A new secret, new impostors and a new first speaker, with the same players and settings.
    func deal() {
        guard dealProblem == nil, let secret = drawSecret() else { return }
        var rng = SystemRandomNumberGenerator()
        let players = state.players
        var names = Draw.impostors(among: players, count: state.settings.impostors, history: state.history, using: &rng)
        #if DEBUG
        // UI tests play a known round: the first player is the impostor.
        if ProcessInfo.processInfo.arguments.contains("-firstPlayerIsImpostor") { names = [players[0]] }
        #endif
        state.history = Draw.record(impostors: names, players: players, in: state.history)
        round = Round(
            players: players,
            impostors: Set(players.indices.filter { names.contains(players[$0]) }),
            secret: secret,
            firstSpeaker: Draw.firstSpeaker(players: players.count, using: &rng)
        )
    }

    func updateRound(_ change: (inout Round) -> Void) {
        guard var round else { return }
        change(&round)
        self.round = round
    }

    func endRound() { round = nil }

    // MARK: Groups

    func saveGroup(name: String) {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        state.groups.removeAll { $0.name == name }
        state.groups.append(PlayerGroup(name: name, players: state.players, settings: state.settings))
    }

    func load(_ group: PlayerGroup) {
        state.players = group.players
        state.settings = group.settings
    }

    func deleteGroups(at offsets: IndexSet) {
        state.groups.remove(atOffsets: offsets)
    }

    // MARK: Custom categories

    /// Saves a new or edited category; `nil` without a name or with fewer than ten words.
    @discardableResult
    func saveCustomCategory(id: UUID = UUID(), name: String, words: [Word]) -> CustomCategory? {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let words = words.compactMap { entry -> Word? in
            let word = entry.word.trimmingCharacters(in: .whitespacesAndNewlines)
            let hint = entry.hint?.trimmingCharacters(in: .whitespacesAndNewlines)
            return word.isEmpty ? nil : Word(word: word, hint: hint?.isEmpty == false ? hint : nil)
        }
        guard !name.isEmpty, words.count >= CustomCategory.minimumWords else { return nil }
        let category = CustomCategory(id: id, name: name, words: words)
        if let index = state.customCategories.firstIndex(where: { $0.id == id }) {
            state.customCategories[index] = category
        } else {
            state.customCategories.append(category)
            state.settings.categoryIDs.insert(id.uuidString)
        }
        return category
    }

    func deleteCustomCategory(_ category: CustomCategory) {
        state.customCategories.removeAll { $0.id == category.id }
        state.settings.categoryIDs.remove(category.id.uuidString)
    }

    // MARK: Private

    /// The selected categories as deck key and words.
    private var selectedWordDecks: [(key: String, words: [Word])] {
        let ids = state.settings.categoryIDs
        return library.categories.filter { ids.contains($0.id) }.map { ("\(library.language.rawValue)/\($0.id)", $0.words) }
            + state.customCategories.filter { ids.contains($0.id.uuidString) }.map { ("custom/\($0.id.uuidString)", $0.words) }
    }

    private func drawSecret() -> Round.Secret? {
        var rng = SystemRandomNumberGenerator()
        switch state.settings.mode {
        case .word:
            guard let deck = selectedWordDecks.randomElement(using: &rng), !deck.words.isEmpty else { return nil }
            let index = state.decks.next(in: deck.key, count: deck.words.count, using: &rng)
            return .word(deck.words[index], showsHint: state.settings.showsHint)
        case .question:
            guard !library.questions.isEmpty else { return nil }
            let index = state.decks.next(in: "\(library.language.rawValue)/questions", count: library.questions.count, using: &rng)
            return .question(library.questions[index])
        }
    }

    private func save() {
        try? FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? JSONEncoder().encode(state).write(to: file, options: .atomic)
    }
}
