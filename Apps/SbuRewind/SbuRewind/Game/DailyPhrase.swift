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
        // A step coprime with the list's length visits every phrase once before repeating; 17 keeps
        // neighbouring days far apart in the list, so tomorrow's phrase is not the next or previous line.
        let index = ((days * 17) % phrases.count + phrases.count) % phrases.count
        return phrases[index]
    }
}
