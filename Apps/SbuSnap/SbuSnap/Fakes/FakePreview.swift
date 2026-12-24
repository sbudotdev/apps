#if DEBUG
import CoreGraphics

/// A preview that only remembers what it was asked to show.
final class FakePreview: PreviewShowing {
    private(set) var frame: CGRect?

    func show(_ frame: CGRect) {
        self.frame = frame
    }

    func hide() {
        frame = nil
    }
}
#endif
