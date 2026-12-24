/// Global shortcuts. The real one asks the system; tests use a fake.
protocol HotKeyRegistering: AnyObject {
    /// Called when a registered shortcut is pressed, in any app.
    var onHotKey: ((SnapCommand) -> Void)? { get set }
    /// Replaces every registered shortcut with these.
    /// - Returns: The commands whose shortcut the system refused, because another app holds it.
    func register(_ shortcuts: [SnapCommand: Shortcut]) -> Set<SnapCommand>
}
