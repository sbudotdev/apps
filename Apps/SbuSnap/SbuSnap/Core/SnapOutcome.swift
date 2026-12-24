/// What a command did.
nonisolated enum SnapOutcome: Equatable, Sendable {
    /// The window took a new frame.
    case placed
    /// The window went back to the frame it had before the first command.
    case restored
    /// The window was already there, or the command had nothing to do.
    case unchanged
    /// No window in front.
    case noWindow
    /// Accessibility is not allowed.
    case noPermission
    /// A full-screen window, a sheet, a window without a title bar, or an ignored app.
    case ignored
}
