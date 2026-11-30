import Foundation
import Testing
@testable import SbuRewind

@MainActor
struct GameStoreTests {
    let defaults: UserDefaults
    let clips = URL.temporaryDirectory.appending(path: UUID().uuidString)

    init() {
        let suite = "rewind.tests.\(UUID())"
        defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
    }

    private func makeStore() -> GameStore { GameStore(defaults: defaults, clips: clips) }

    @Test func oneNameStartsTheSoloGameAndBlankNamesGetADefault() {
        let store = makeStore()
        store.start(names: [" "])
        #expect(store.match?.kind == .solo)
        #expect(store.match?.rounds.count == Match.soloRounds)
        #expect(store.playerNames == [GameStore.defaultName(0)])
    }

    @Test func changingTheLanguageMidGameLeavesTheGamesLanguage() {
        let store = makeStore()
        store.language = .italian
        store.start(names: ["Anna"])
        store.language = .english
        #expect(store.match?.language == .italian)
        #expect(store.match.map { $0.rounds.allSatisfy { Phrases.italian.contains($0.phrase ?? "") } } == true)
    }

    @Test func theOtherVoiceNoticeSurvivesARelaunch() {
        let store = makeStore()
        store.startDaily(on: Date(timeIntervalSince1970: 1_796_000_000))
        store.setPhoneVoiceDefault(false)
        #expect(makeStore().match?.isPhoneVoiceDefault == false)
    }

    @Test func twoNamesStartAParty() {
        let store = makeStore()
        store.start(names: ["Anna", "Bruno"])
        #expect(store.match?.kind == .party)
        #expect(makeStore().playerNames == ["Anna", "Bruno"])
    }

    @Test func sevenPlayersAreTooMany() {
        let store = makeStore()
        store.start(names: Array(repeating: "x", count: 7))
        #expect(store.match == nil)
    }

    @Test func theGameResumesAtTheTurnInProgress() {
        let store = makeStore()
        store.start(names: ["Anna", "Bruno"])
        store.confirmOriginal()
        #expect(makeStore().match?.step == .turn(player: 1))
    }

    @Test func theFirstRecordGivesNoClosure() {
        let store = makeStore()
        store.start(names: ["Anna"])
        store.confirmAttempt(score: 40)
        #expect(store.record == 40)
        #expect(store.lastAttemptBeatRecord)
        #expect(!store.isShowingClosure)
    }

    @Test func beatingARecordGivesTheClosureOnceAGame() {
        let store = makeStore()
        store.start(names: ["Anna"])
        store.confirmAttempt(score: 40)
        store.next()
        store.endMatch()

        store.start(names: ["Anna"])
        store.confirmAttempt(score: 50)
        #expect(store.isShowingClosure)
        store.isShowingClosure = false
        store.next()
        store.confirmAttempt(score: 60)
        #expect(store.record == 60)
        #expect(!store.isShowingClosure)
    }

    @Test func aLowerScoreLeavesTheRecord() {
        let store = makeStore()
        store.start(names: ["Anna"])
        store.confirmAttempt(score: 70)
        store.next()
        store.confirmAttempt(score: 20)
        #expect(store.record == 70)
        #expect(!store.lastAttemptBeatRecord)
    }

    @Test func theDailyGameCountsOnceADay() {
        let store = makeStore()
        let today = Date(timeIntervalSince1970: 1_796_000_000)
        #expect(store.dailyScore(on: today) == nil)
        store.startDaily(on: today)
        #expect(store.match?.kind == .daily)
        store.confirmAttempt(score: 82, on: today)
        store.next()
        store.endMatch()

        #expect(store.dailyScore(on: today) == 82)
        store.startDaily(on: today)
        #expect(store.match == nil)
        #expect(store.dailyScore(on: today.addingTimeInterval(86_400)) == nil)
    }

    @Test func endingTheGameDeletesItsClips() throws {
        let store = makeStore()
        store.start(names: ["Anna", "Bruno"])
        let original = try #require(store.originalURL)
        try Data([1]).write(to: original)
        store.endMatch()
        #expect(!FileManager.default.fileExists(atPath: original.path()))
        #expect(store.match == nil)
    }

    @Test func resettingTheRecordForgetsIt() {
        let store = makeStore()
        store.start(names: ["Anna"])
        store.confirmAttempt(score: 30)
        store.resetRecord()
        #expect(makeStore().record == 0)
    }

    @Test func aRandomPhraseIsNeverTheCurrentOne() {
        let store = makeStore()
        store.start(names: ["Anna", "Bruno"])
        let first = store.randomPhrase()
        store.choosePhrase(first)
        for _ in 0..<20 { #expect(store.randomPhrase() != first) }
    }
}
