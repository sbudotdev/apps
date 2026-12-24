/// What to show for a key.
nonisolated enum ShortcutKey {
    /// Keys with no character of their own, by hardware key code.
    private static let named: [UInt16: String] = [
        123: "←", 124: "→", 125: "↓", 126: "↑", 36: "↩", 76: "⌤", 51: "⌫", 117: "⌦", 49: "␣", 48: "⇥", 53: "⎋",
        115: "↖", 119: "↘", 116: "⇞", 121: "⇟",
        122: "F1", 120: "F2", 99: "F3", 118: "F4", 96: "F5", 97: "F6", 98: "F7", 100: "F8", 101: "F9", 109: "F10",
        103: "F11", 111: "F12",
    ]

    /// - Parameter characters: What the key types without modifiers on the current keyboard layout.
    /// - Returns: `nil` when the key has nothing to show, as a modifier pressed alone.
    static func label(keyCode: UInt16, characters: String?) -> String? {
        if let name = named[keyCode] { return name }
        guard let characters, let first = characters.first, !first.isWhitespace, first.unicodeScalars.allSatisfy({ $0.value > 32 && !(0xF700...0xF8FF).contains($0.value) })
        else { return nil }
        return String(first).uppercased()
    }
}
