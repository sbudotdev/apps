import CoreGraphics

/// The zoom and position shared by the two panes, so they always show the same part of the picture.
nonisolated struct ZoomState: Equatable {
    static let range: ClosedRange<CGFloat> = 1...8

    var scale: CGFloat = 1
    var offset = CGSize.zero

    /// The scale kept in range; back at 1 the picture is centred again.
    mutating func setScale(_ scale: CGFloat) {
        self.scale = min(max(scale, Self.range.lowerBound), Self.range.upperBound)
        if self.scale == 1 {
            offset = .zero
        }
    }

    /// Moves the picture, only when zoomed: at 1 it fills its pane and has nowhere to go.
    mutating func pan(from start: CGSize, by translation: CGSize) {
        guard scale > 1 else { return }

        offset = CGSize(width: start.width + translation.width, height: start.height + translation.height)
    }
}
