import Foundation

/// Today's phrase: the same for everyone with the same language, picked from the list with the date as the seed.
nonisolated enum DailyPhrase {
    /// The day the list starts from.
    private static let epoch = DateComponents(year: 2026, month: 1, day: 1)

    /// `yyyy-MM-dd` in the device's calendar: one daily game per day.
    static func day(of date: Date, calendar: Calendar = .current) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year!, parts.month!, parts.day!)
    }

    static func phrase(on date: Date, from phrases: [String], calendar: Calendar = .current) -> String {
        let start = calendar.date(from: epoch)!
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: start), to: calendar.startOfDay(for: date)).day!
        // Stepping by a prime visits every phrase once before repeating, in an order that does not follow the list.
        let index = ((days * 7_919) % phrases.count + phrases.count) % phrases.count
        return phrases[index]
    }
}
