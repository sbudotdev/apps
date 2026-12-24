/// The modifier keys of a shortcut.
nonisolated struct ShortcutModifiers: OptionSet, Codable, Hashable, Sendable {
    let rawValue: Int

    static let control = ShortcutModifiers(rawValue: 1)
    static let option = ShortcutModifiers(rawValue: 2)
    static let shift = ShortcutModifiers(rawValue: 4)
    static let command = ShortcutModifiers(rawValue: 8)

    /// In the order macOS writes them.
    var symbols: String {
        var text = ""
        if contains(.control) { text += "⌃" }
        if contains(.option) { text += "⌥" }
        if contains(.shift) { text += "⇧" }
        if contains(.command) { text += "⌘" }
        return text
    }

    /// A global shortcut needs Control, Option or Command: a letter alone, or with Shift, is typing.
    var canBeGlobal: Bool {
        !isDisjoint(with: [.control, .option, .command])
    }
}
