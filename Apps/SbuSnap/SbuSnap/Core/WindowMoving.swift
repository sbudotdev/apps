import CoreGraphics

/// Reads and sets the frame of the window in front. The real one talks to Accessibility.
protocol WindowMoving: AnyObject {
    /// `false` until the user allows Accessibility, and again if they take it away.
    var isTrusted: Bool { get }
    /// Asks the user for Accessibility and opens System Settings on its pane.
    func requestAccess()
    /// The app in front, never Sbu Snap itself. Needs no permission.
    func frontApp() -> SnapApp?
    /// The focused window of the app in front, never one of Sbu Snap's own.
    func frontWindow() -> SnapWindow?
    /// Moves and sizes the window.
    /// - Returns: The frame it really took: a window with a minimum size keeps its own size.
    @discardableResult
    func setFrame(_ frame: CGRect, of window: SnapWindow) -> CGRect?
}
