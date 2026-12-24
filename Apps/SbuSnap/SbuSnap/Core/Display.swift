import CoreGraphics

/// One display, origin at the top left of the main one, as Accessibility positions are.
nonisolated struct Display: Equatable, Sendable {
    /// The whole display.
    var frame: CGRect
    /// The display without the menu bar and the Dock.
    var visibleFrame: CGRect

    /// Sixths are proposed by dragging only where three columns are still wide: 21:9 and wider.
    var isUltraWide: Bool {
        frame.width >= frame.height * 2.3
    }
}
