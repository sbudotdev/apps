import Foundation
import Testing
@testable import SbuSocial

struct ShieldSettingsTests {
    private let now = Date(timeIntervalSince1970: 1_792_000_000)
    private let calendar = Calendar(identifier: .gregorian)

    @Test func offAndEmptyUntilYouChoose() {
        let defaults = UserDefaults(suiteName: "ShieldSettingsTests-\(UUID())")!
        let settings = ShieldSettings.load(from: defaults)
        #expect(!settings.isOn)
        #expect(settings.appCount == 0)
        #expect(!settings.isShielding(now: now))
    }

    @Test func everythingSurvivesARelaunch() {
        let defaults = UserDefaults(suiteName: "ShieldSettingsTests-\(UUID())")!
        var settings = ShieldSettings()
        settings.isOn = true
        settings.focusEnd = now
        settings.save(to: defaults)
        #expect(ShieldSettings.load(from: defaults) == settings)
    }

    @Test func aStoreWrittenBeforeTheChiaveStillDecodes() {
        // The bytes the build of 24/12/2026 (73707cd7) saves, before the key fields existed.
        let stored = #"{"selection":{"applicationTokens":[],"categoryTokens":[],"untokenizedWebDomainIdentifiers":[],"webDomainTokens":[],"untokenizedApplicationIdentifiers":[],"includeEntireCategory":false,"untokenizedCategoryIdentifiers":[]},"limitDay":"2026-12-24","isOn":true,"focusEnd":813692800,"postModeEnd":813693400}"#
        let defaults = UserDefaults(suiteName: "ShieldSettingsTests-\(UUID())")!
        defaults.set(Data(stored.utf8), forKey: "shield")
        let settings = ShieldSettings.load(from: defaults)
        #expect(settings.isOn)
        #expect(settings.focusEnd == Date(timeIntervalSinceReferenceDate: 813_692_800))
        #expect(settings.limitDay == "2026-12-24")
        #expect(settings.postModeEnd == Date(timeIntervalSinceReferenceDate: 813_693_400))
        #expect(!settings.hasKey)
        #expect(!settings.isKeyLocked)
        #expect(settings.emergencyUnlocksLeft == 5)
    }

    @Test func theKeySurvivesARelaunch() {
        let defaults = UserDefaults(suiteName: "ShieldSettingsTests-\(UUID())")!
        var settings = ShieldSettings()
        settings.keyHash = Data(repeating: 1, count: 32)
        settings.keySalt = Data(repeating: 2, count: 16)
        settings.keyLockedSince = now
        settings.emergencyLeft = 3
        settings.save(to: defaults)
        #expect(ShieldSettings.load(from: defaults) == settings)
    }

    nonisolated struct Case: Sendable, CustomTestStringConvertible {
        var isOn = false
        var focusIn: TimeInterval?
        var limitToday = false
        var postIn: TimeInterval?
        var keyLocked = false
        let up: Bool
        let testDescription: String
    }

    nonisolated static let cases: [Case] = [
        Case(up: false, testDescription: "nothing holds it"),
        Case(isOn: true, up: true, testDescription: "the switch"),
        Case(focusIn: 60, up: true, testDescription: "a running focus"),
        Case(focusIn: -60, up: false, testDescription: "a finished focus"),
        Case(limitToday: true, up: true, testDescription: "today's limit"),
        Case(isOn: true, focusIn: 60, limitToday: true, postIn: 300, up: false, testDescription: "Modalità post beats everything"),
        Case(isOn: true, postIn: -1, up: true, testDescription: "a finished Modalità post"),
        Case(keyLocked: true, up: true, testDescription: "the key lock alone"),
        Case(focusIn: -60, keyLocked: true, up: true, testDescription: "a focus that ended while key-locked"),
        Case(isOn: true, postIn: 300, keyLocked: true, up: true, testDescription: "the key lock beats Modalità post"),
    ]

    @Test(arguments: cases)
    func whyTheShieldIsUp(_ test: Case) {
        var settings = ShieldSettings()
        settings.isOn = test.isOn
        settings.focusEnd = test.focusIn.map(now.addingTimeInterval)
        settings.limitDay = test.limitToday ? ShieldSettings.day(now, calendar: calendar) : nil
        settings.postModeEnd = test.postIn.map(now.addingTimeInterval)
        settings.keyLockedSince = test.keyLocked ? now.addingTimeInterval(-3600) : nil
        #expect(settings.isShielding(now: now, calendar: calendar) == test.up)
    }

    @Test func yesterdaysLimitNoLongerHolds() throws {
        var settings = ShieldSettings()
        let yesterday = try #require(calendar.date(byAdding: .day, value: -1, to: now))
        settings.limitDay = ShieldSettings.day(yesterday, calendar: calendar)
        #expect(!settings.isShielding(now: now, calendar: calendar))
    }
}
