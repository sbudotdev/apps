import Foundation
import Testing
@testable import SbuSnap

struct PlacedTallyTests {
    let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Rome")!
        return calendar
    }()

    func date(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    @Test func `windows placed on the same day add up`() {
        var tally = PlacedTally()
        tally.record(at: date(24, 9), calendar: calendar)
        tally.record(at: date(24, 23, 59), calendar: calendar)
        #expect(tally.count(on: date(24, 23, 59), calendar: calendar) == 2)
    }

    @Test func `the first window after midnight starts again from one`() {
        var tally = PlacedTally()
        tally.record(at: date(24, 23, 59), calendar: calendar)
        tally.record(at: date(25, 0, 0), calendar: calendar)
        #expect(tally.count(on: date(25, 0, 1), calendar: calendar) == 1)
    }

    @Test func `after midnight the count reads zero before any window`() {
        var tally = PlacedTally()
        tally.record(at: date(24, 12), calendar: calendar)
        #expect(tally.count(on: date(25, 0, 0), calendar: calendar) == 0)
        #expect(tally.count(on: date(24, 18), calendar: calendar) == 1)
    }

    @Test func `a saved tally comes back as it was`() {
        var tally = PlacedTally()
        tally.record(at: date(24, 12), calendar: calendar)
        #expect(PlacedTally(day: tally.day, count: tally.count) == tally)
    }
}
