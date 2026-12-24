/// A key with its modifiers, and whether it is in use.
nonisolated struct Shortcut: Codable, Hashable, Sendable {
    /// The hardware key code: the same physical key on every keyboard layout.
    var keyCode: UInt16
    var modifiers: ShortcutModifiers
    /// What to show for the key: "←", "U", "↩".
    var key: String
    /// A shortcut switched off keeps its keys but does not answer.
    var isOn = true

    /// The modifiers in the order macOS writes them, then the key: "⌃⌥←".
    var symbols: String {
        modifiers.symbols + key
    }

    /// Two shortcuts clash when they are the same keys, on or off.
    func hasSameKeys(as other: Shortcut) -> Bool {
        keyCode == other.keyCode && modifiers == other.modifiers
    }
}
