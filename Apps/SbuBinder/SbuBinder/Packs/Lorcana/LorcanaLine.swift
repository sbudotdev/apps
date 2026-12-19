import Foundation

/// Reads Lorcana's identifying line, "127/204 • IT • 5", from recognized text.
///
/// The key is what `Tools/cards/build_lorcana.py` stores as `line_key`: the part before the language,
/// without spaces, a bar, then the part after it, all uppercased ("127/204|5"). Numbers can sit above the
/// set's total (Enchanted, 205/204) and carry letters (4a/204, 24A/P2, 1/DIS, 1 TFC • EN • 4/P1).
nonisolated enum LorcanaLine {
    static let languages = ["EN", "IT", "FR", "DE", "JA", "ZH"]

    // Lenient on what OCR does to small print: bullets read as dots, dashes or nothing, l and O for 1 and 0.
    // ponytail: a Regex literal is never mutated after creation; Swift just does not mark Regex Sendable.
    nonisolated(unsafe) private static let pattern = /(?<left>[0-9OoIl|]{1,3}[a-eA-B]?\s*\/\s*[A-Z0-9OIl]{1,4}|[0-9OIl]{1,2}\s*TFC)[^A-Za-z0-9\/]*(?<language>EN|[I|l1]T|FR|DE|JA|ZH)[^A-Za-z0-9\/]*(?<right>[0-9OIl]{1,2}\s*\/\s*P[0-9Il]|Q[0-9Il]|[0-9OIl]{1,2})(?![0-9])/

    static func read(_ text: String) -> LineReading? {
        guard let match = text.firstMatch(of: pattern) else { return nil }
        let left = canonical(String(match.left))
        let right = canonical(String(match.right))
        // OCR reads the I of IT as | or l; no other language ends in T.
        let language = match.language.hasSuffix("T") ? "it" : String(match.language).lowercased()
        return LineReading(key: "\(left)|\(right)", language: language)
    }

    /// Uppercased, without spaces, with the confusions no catalog key contains undone (O, L and | are never in one).
    static func canonical(_ text: String) -> String {
        String(text.uppercased().compactMap { character -> Character? in
            switch character {
            case " ": nil
            case "O": "0"
            case "L", "|": "1"
            default: character
            }
        })
    }

    /// Other keys OCR could have meant, swapping the pairs it confuses that keys do contain (I/1, S/5, B/8).
    /// The catalog decides which exist. Capped, so a garbled line costs a handful of lookups.
    static func alternatives(of key: String, limit: Int = 16) -> [String] {
        let swaps: [Character: Character] = ["I": "1", "1": "I", "S": "5", "5": "S", "B": "8", "8": "B"]
        var results = [""]
        for character in key {
            let options = [character] + (swaps[character].map { [$0] } ?? [])
            results = results.flatMap { prefix in options.map { prefix + String($0) } }
            if results.count > limit { results = Array(results.prefix(limit)) }
        }
        return results.filter { $0 != key }
    }
}
