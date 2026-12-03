import Foundation
import Testing
@testable import SbuIntruso

struct GameStoreTests {
    let file = URL.temporaryDirectory.appending(path: "intruso-\(UUID()).json")

    private func makeStore(players: [String] = []) -> GameStore {
        let store = GameStore(file: file)
        for name in players { _ = store.addPlayer(name) }
        return store
    }

    @Test func playerNamesAreTrimmedAndCannotRepeat() {
        let store = makeStore()
        #expect(store.addPlayer("  Anna ") == .added)
        #expect(store.addPlayer("anna") == .duplicate)
        #expect(store.addPlayer("   ") == .empty)
        #expect(store.state.players == ["Anna"])
    }

    @Test func twentyPlayersAtMost() {
        let store = makeStore(players: (1...20).map { "P\($0)" })
        #expect(store.addPlayer("Ventuno") == .full)
    }

    @Test func threePlayersAreNeededToDeal() {
        let store = makeStore(players: ["Anna", "Bea"])
        #expect(store.dealProblem == .fewPlayers)
        _ = store.addPlayer("Carlo")
        #expect(store.dealProblem == nil)
    }

    @Test func wordModeNeedsACategory() {
        let store = makeStore(players: ["Anna", "Bea", "Carlo"])
        store.state.settings.categoryIDs = []
        #expect(store.dealProblem == .noCategory)
        store.state.settings.mode = .question
        #expect(store.dealProblem == nil)
    }

    @Test func removingPlayersLowersTheImpostorsToTheNewMaximum() {
        let store = makeStore(players: ["A", "B", "C", "D", "E", "F"])
        store.state.settings.impostors = 2
        store.removePlayers(at: [0])
        #expect(store.state.settings.impostors == 1)
    }

    @Test func dealingStartsARoundAndRecordsTheImpostor() throws {
        let store = makeStore(players: ["Anna", "Bea", "Carlo"])
        store.state.settings.categoryIDs = ["food"]
        store.deal()
        let round = try #require(store.round)
        #expect(round.impostors.count == 1)
        guard case .word(let word, true) = round.secret else { Issue.record("not a word round"); return }
        #expect(store.library.categories.first { $0.id == "food" }?.words.contains(word) == true)
        let impostor = round.players[try #require(round.impostors.first)]
        #expect(store.state.history[impostor] == 0)
    }

    @Test func aCustomCategoryIsPlayedLikeABundledOne() throws {
        let store = makeStore(players: ["Anna", "Bea", "Carlo"])
        let words = (1...10).map { Word(word: "parola \($0)") }
        let category = try #require(store.saveCustomCategory(name: "Ufficio", words: words))
        store.state.settings.categoryIDs = [category.id.uuidString]
        store.deal()
        guard case .word(let word, _) = try #require(store.round).secret else { Issue.record("not a word round"); return }
        #expect(words.contains(word))
    }

    @Test func aCustomCategoryNeedsANameAndTenWords() {
        let store = makeStore()
        #expect(store.saveCustomCategory(name: "Ufficio", words: (1...9).map { Word(word: "p\($0)") }) == nil)
        #expect(store.saveCustomCategory(name: " ", words: (1...10).map { Word(word: "p\($0)") }) == nil)
        #expect(store.saveCustomCategory(name: "Ufficio", words: (1...10).map { Word(word: "p\($0)") } + [Word(word: " ")])?.words.count == 10)
    }

    @Test func deletingACustomCategoryUnselectsIt() throws {
        let store = makeStore()
        let category = try #require(store.saveCustomCategory(name: "Ufficio", words: (1...10).map { Word(word: "p\($0)") }))
        store.state.settings.categoryIDs.insert(category.id.uuidString)
        store.deleteCustomCategory(category)
        #expect(store.state.customCategories.isEmpty)
        #expect(!store.state.settings.categoryIDs.contains(category.id.uuidString))
    }

    @Test func questionModeDealsAQuestionPair() throws {
        let store = makeStore(players: ["Anna", "Bea", "Carlo"])
        store.state.settings.mode = .question
        store.deal()
        guard case .question = try #require(store.round).secret else { Issue.record("not a question round"); return }
    }

    @Test func aSavedGroupBringsBackPlayersAndSettings() throws {
        let store = makeStore(players: ["Anna", "Bea", "Carlo"])
        store.state.settings.showsHint = false
        store.saveGroup(name: "Venerdì")
        store.removePlayers(at: [0, 1, 2])
        store.state.settings.showsHint = true
        store.load(try #require(store.state.groups.first))
        #expect(store.state.players == ["Anna", "Bea", "Carlo"])
        #expect(store.state.settings.showsHint == false)
    }

    @Test func everythingButTheRoundSurvivesARelaunch() {
        let store = makeStore(players: ["Anna", "Bea", "Carlo"])
        store.state.language = .english
        store.deal()
        let relaunched = GameStore(file: file)
        #expect(relaunched.state == store.state)
        #expect(relaunched.round == nil)
        #expect(relaunched.library.language == .english)
    }
}
