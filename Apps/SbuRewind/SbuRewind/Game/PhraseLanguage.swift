import Foundation

/// The language of the phrases in the list and of the phone's voice, chosen in settings.
nonisolated enum PhraseLanguage: String, CaseIterable, Codable, Sendable {
    case italian = "it"
    case english = "en"

    /// Italian on an Italian device, English everywhere else.
    static var deviceDefault: PhraseLanguage {
        Locale.current.language.languageCode?.identifier == "it" ? .italian : .english
    }

    /// The BCP 47 code of the system voice.
    var voiceLanguage: String {
        switch self {
        case .italian: "it-IT"
        case .english: "en-US"
        }
    }

    var phrases: [String] {
        switch self {
        case .italian: Phrases.italian
        case .english: Phrases.english
        }
    }
}
