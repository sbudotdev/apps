import Foundation
import Testing
@testable import SbuClean

struct SavedStateTests {
    @Test func roundTrip() throws {
        let store = StateStore(directory: try TestData.folder())
        var state = SavedState()
        state.sources = [Source(kind: .folder, bookmark: Data([1, 2]), name: "Foto", path: "/Volumes/Foto"), Source(kind: .photosLibrary, name: "Libreria Foto", path: "")]
        state.rules = RulePreset.originals.rules
        state.rules[2].isOn = false
        state.locked = ["/a.jpg"]
        state.level = 0.3
        state.gap = TimeGap(isOn: true, seconds: 5, holdsForScreenshots: false)
        state.formats.includesEveryFile = true
        store.save(state)
        #expect(store.load() == state)
    }

    @Test func aMissingFileIsTheDefault() throws {
        let state = StateStore(directory: try TestData.folder()).load()
        #expect(state == SavedState())
        #expect(state.rules == RulePreset.best.rules)
        #expect(state.level == Regrouper.defaultLevel)
        #expect(!state.gap.isOn && state.gap.holdsForScreenshots)
    }

    @Test func aFileWithOnlySomeFieldsStillOpens() throws {
        let json = #"{"version":1,"level":0.9,"rules":[{"rule":"oldest","isOn":false},{"rule":"oldest","isOn":true}]}"#
        let state = try JSONDecoder().decode(SavedState.self, from: Data(json.utf8))
        #expect(state.level == 0.9)
        #expect(state.sources.isEmpty)
        // The saved rule first and once, then the ones the file lacks.
        #expect(state.rules.first == RuleSetting(rule: .oldest, isOn: false))
        #expect(state.rules.count == MarkRule.allCases.count)
        #expect(Set(state.rules.map(\.rule)) == Set(MarkRule.allCases))
    }

    @Test func aBrokenFileIsTheDefault() throws {
        let store = StateStore(directory: try TestData.folder())
        try FileManager.default.createDirectory(at: store.url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("not json".utf8).write(to: store.url)
        #expect(store.load() == SavedState())
    }
}
