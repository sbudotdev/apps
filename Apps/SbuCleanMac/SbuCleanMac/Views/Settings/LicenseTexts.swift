import Foundation

/// The licences of the two typefaces, from the SbuKit resources.
nonisolated enum LicenseTexts {
    // shortcut: SbuKit keeps its bundle to itself, so the app finds it by name; replace with a
    // public SbuKit licences view for the Mac when there is one.
    static func text(named name: String) -> String? {
        guard let url = Bundle.main.url(forResource: "SbuKit_SbuKit", withExtension: "bundle"),
              let file = Bundle(url: url)?.url(forResource: name, withExtension: "txt") else { return nil }

        return try? String(contentsOf: file, encoding: .utf8)
    }
}
