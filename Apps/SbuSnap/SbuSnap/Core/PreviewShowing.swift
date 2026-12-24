import CoreGraphics

/// The rectangle that shows where a dragged window will go.
protocol PreviewShowing: AnyObject {
    /// - Parameter frame: Origin at the top left of the main display.
    func show(_ frame: CGRect)
    func hide()
}
