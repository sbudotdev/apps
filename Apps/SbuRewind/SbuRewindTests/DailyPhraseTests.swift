import Foundation
import Testing
@testable import SbuRewind

struct DailyPhraseTests {
    let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Rome")!
        return calendar
    }()

    private func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
    }

    @Test func theSameDayGivesTheSamePhraseAllDayLong() {
        let morning = DailyPhrase.phrase(on: date(2026, 11, 30, hour: 0), from: Phrases.italian, calendar: calendar)
        let night = DailyPhrase.phrase(on: date(2026, 11, 30, hour: 23), from: Phrases.italian, calendar: calendar)
        #expect(morning == night)
        #expect(DailyPhrase.day(of: date(2026, 11, 30), calendar: calendar) == "2026-11-30")
    }

    @Test func everyPhraseComesOnceBeforeAnyRepeats() {
        let list = Phrases.english
        let days = (0..<list.count).map { calendar.date(byAdding: .day, value: $0, to: date(2026, 3, 1))! }
        let phrases = days.map { DailyPhrase.phrase(on: $0, from: list, calendar: calendar) }
        #expect(Set(phrases).count == list.count)
    }

    @Test func daysBeforeTheEpochStillPickAPhrase() {
        #expect(Phrases.italian.contains(DailyPhrase.phrase(on: date(2025, 6, 1), from: Phrases.italian, calendar: calendar)))
    }

    @Test(arguments: PhraseLanguage.allCases)
    func theListsHaveNoDuplicates(language: PhraseLanguage) {
        #expect(Set(language.phrases).count == language.phrases.count)
        #expect(language.phrases.count >= 30)
    }
}
