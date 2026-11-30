import Foundation

/// The daily result as one line of text to share: «Sbu Rewind · 30 nov · 82».
nonisolated enum DailyShare {
    static func text(score: Int, on date: Date = .now, locale: Locale = .current) -> String {
        let day = date.formatted(.dateTime.day().month(.abbreviated).locale(locale))
        return "Sbu Rewind · \(day) · \(score)"
    }
}
