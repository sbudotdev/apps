/// Why a shortcut was not taken.
nonisolated enum ShortcutIssue: Equatable, Sendable {
    /// A key alone, or with Shift only: it would stop that key from typing.
    case needsModifier
    /// Another command already has these keys.
    case clash(SnapCommand)
}
