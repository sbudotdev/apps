import CoreGraphics

extension CGRect {
    /// The same rectangle with the vertical axis turned over: AppKit counts from the bottom of the main
    /// display, Accessibility from its top. The same call goes both ways.
    nonisolated func flipped(mainDisplayHeight: CGFloat) -> CGRect {
        CGRect(x: minX, y: mainDisplayHeight - maxY, width: width, height: height)
    }
}
