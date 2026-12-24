#if DEBUG
/// Shortcuts that reach no system: tests press them by hand.
final class FakeHotKeys: HotKeyRegistering {
    var onHotKey: ((SnapCommand) -> Void)?
    /// Commands whose shortcut "another app" holds.
    var taken: Set<SnapCommand> = []
    private(set) var registered: [SnapCommand: Shortcut] = [:]

    func register(_ shortcuts: [SnapCommand: Shortcut]) -> Set<SnapCommand> {
        registered = shortcuts.filter { !taken.contains($0.key) }
        return taken.intersection(shortcuts.keys)
    }

    /// Presses the shortcut of `command`, if it is registered.
    func press(_ command: SnapCommand) {
        guard registered[command] != nil else { return }
        onHotKey?(command)
    }
}
#endif
