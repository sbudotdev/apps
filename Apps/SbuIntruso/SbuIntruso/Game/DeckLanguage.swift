import Foundation

/// The language of the bundled words and questions: the app's language by default, switchable in settings.
nonisolated enum DeckLanguage: String, CaseIterable, Codable, Sendable {
    case italian = "it"
    case english = "en"

    /// Italian on an Italian device, English everywhere else.
    static var deviceDefault: DeckLanguage {
        Locale.current.language.languageCode?.identifier == "it" ? .italian : .english
    }
}
