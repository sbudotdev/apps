import Foundation

/// A copy's language as people read it: "Italiano" for `it`.
enum LanguageName {
    static func of(_ code: String) -> String {
        Locale.current.localizedString(forLanguageCode: code)?.localizedCapitalized ?? code.uppercased()
    }
}
