#if DEBUG
/// "Open at login" kept in memory. Like the system's, it outlives the model that reads it.
final class FakeLoginItem: LoginItemControlling {
    struct Refused: Error {}

    private(set) var isEnabled = false
    var refuses = false

    func setEnabled(_ isEnabled: Bool) throws {
        if refuses { throw Refused() }
        self.isEnabled = isEnabled
    }
}
#endif
