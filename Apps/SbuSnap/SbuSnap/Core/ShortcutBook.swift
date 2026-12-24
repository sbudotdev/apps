/// The shortcut of every command.
nonisolated struct ShortcutBook: Codable, Equatable, Sendable {
    private(set) var shortcuts: [SnapCommand: Shortcut]

    init(shortcuts: [SnapCommand: Shortcut] = ShortcutBook.defaults) {
        self.shortcuts = shortcuts
    }

    subscript(command: SnapCommand) -> Shortcut? {
        shortcuts[command]
    }

    /// The shortcuts that answer now.
    var active: [SnapCommand: Shortcut] {
        shortcuts.filter(\.value.isOn)
    }

    /// The other command that already has these keys, if any.
    func clash(of shortcut: Shortcut, for command: SnapCommand) -> SnapCommand? {
        SnapCommand.allCases.first { $0 != command && shortcuts[$0]?.hasSameKeys(as: shortcut) == true }
    }

    /// Gives `command` a shortcut, unless another command has the same keys.
    /// - Returns: The command it clashes with; `nil` when the shortcut was set.
    @discardableResult
    mutating func set(_ shortcut: Shortcut, for command: SnapCommand) -> SnapCommand? {
        if let other = clash(of: shortcut, for: command) { return other }
        shortcuts[command] = shortcut
        return nil
    }

    mutating func clear(_ command: SnapCommand) {
        shortcuts[command] = nil
    }

    mutating func setOn(_ isOn: Bool, for command: SnapCommand) {
        shortcuts[command]?.isOn = isOn
    }

    /// Control-Option with the arrows for the halves, U I J K for the quarters, D F G for the thirds,
    /// E R T for the two thirds, 1 to 6 for the sixths; Command added for the displays.
    static let defaults: [SnapCommand: Shortcut] = {
        let base: ShortcutModifiers = [.control, .option]
        let keys: [(SnapCommand, UInt16, String, ShortcutModifiers)] = [
            (.leftHalf, 123, "←", base), (.rightHalf, 124, "→", base),
            (.topHalf, 126, "↑", base), (.bottomHalf, 125, "↓", base),
            (.topLeft, 32, "U", base), (.topRight, 34, "I", base),
            (.bottomLeft, 38, "J", base), (.bottomRight, 40, "K", base),
            (.leftThird, 2, "D", base), (.centerThird, 3, "F", base), (.rightThird, 5, "G", base),
            (.leftTwoThirds, 14, "E", base), (.centerTwoThirds, 15, "R", base), (.rightTwoThirds, 17, "T", base),
            (.topLeftSixth, 18, "1", base), (.topCenterSixth, 19, "2", base), (.topRightSixth, 20, "3", base),
            (.bottomLeftSixth, 21, "4", base), (.bottomCenterSixth, 23, "5", base), (.bottomRightSixth, 22, "6", base),
            (.maximize, 36, "↩", base), (.center, 8, "C", base), (.restore, 51, "⌫", base),
            (.nextDisplay, 124, "→", base.union(.command)), (.previousDisplay, 123, "←", base.union(.command)),
        ]
        return Dictionary(uniqueKeysWithValues: keys.map { ($0.0, Shortcut(keyCode: $0.1, modifiers: $0.3, key: $0.2)) })
    }()
}
