import CoreGraphics
@testable import SbuSnap

/// A mover with one window in front and no system behind it.
final class FakeWindowMover: WindowMoving {
    var isTrusted = true
    var window: SnapWindow?
    /// A window that cannot get smaller than this keeps its size, as real ones do.
    var minimumSize = CGSize.zero
    private(set) var setFrames: [CGRect] = []

    init(window: SnapWindow? = SnapWindow(id: 1, frame: CGRect(x: 100, y: 100, width: 800, height: 600), appID: "dev.example.editor")) {
        self.window = window
    }

    func frontWindow() -> SnapWindow? {
        window
    }

    func setFrame(_ frame: CGRect, of window: SnapWindow) -> CGRect? {
        let taken = CGRect(
            origin: frame.origin,
            size: CGSize(width: max(frame.width, minimumSize.width), height: max(frame.height, minimumSize.height)))
        setFrames.append(taken)
        if self.window?.id == window.id {
            self.window?.frame = taken
        }
        return taken
    }
}
