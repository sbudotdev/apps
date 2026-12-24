import AppKit

/// The displays as the commands need them.
enum ScreenDisplays {
    /// The height of the main display, the one both coordinate systems start from.
    static var mainHeight: CGFloat {
        NSScreen.screens.first?.frame.height ?? 0
    }

    /// Left to right, then top to bottom: "next display" follows the desk, not the order of connection.
    static func current() -> [Display] {
        let height = mainHeight
        return NSScreen.screens
            .map {
                Display(
                    frame: $0.frame.flipped(mainDisplayHeight: height),
                    visibleFrame: $0.visibleFrame.flipped(mainDisplayHeight: height))
            }
            .sorted { ($0.frame.minX, $0.frame.minY) < ($1.frame.minX, $1.frame.minY) }
    }
}
