import CoreGraphics

/// A window of another app, as the mover sees it.
nonisolated struct SnapWindow: Equatable, Sendable {
    /// Stable for the session: the frame to restore is kept under it.
    var id: Int
    var frame: CGRect
    /// The bundle identifier of the app that owns it.
    var appID: String?
    /// The app's name, for the list of ignored apps.
    var appName: String?
    /// `false` for full-screen windows, sheets and windows without a title bar: they are left alone.
    var isMovable = true
}
