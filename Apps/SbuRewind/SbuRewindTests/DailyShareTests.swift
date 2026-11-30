import Foundation
import Testing
@testable import SbuRewind

struct DailyShareTests {
    @Test func theResultIsOneLineWithTheDayAndTheScore() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        let date = calendar.date(from: DateComponents(year: 2026, month: 11, day: 29, hour: 12))!
        #expect(DailyShare.text(score: 82, on: date, locale: Locale(identifier: "it_IT")) == "Sbu Rewind · 29 nov · 82")
    }
}
