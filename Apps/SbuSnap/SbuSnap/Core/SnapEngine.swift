import CoreGraphics

/// Runs a command on the window in front and remembers, per window, the frame to restore.
final class SnapEngine {
    /// Space at the screen edges and between windows.
    var gap: CGFloat = 0
    /// Bundle identifiers of the apps where commands do nothing.
    var ignoredApps: Set<String> = []

    private let mover: any WindowMoving
    private let displays: () -> [Display]
    /// The frame each window had before its first command. In memory only: it ends with the session.
    private var previousFrames: [Int: CGRect] = [:]

    init(mover: any WindowMoving, displays: @escaping () -> [Display]) {
        self.mover = mover
        self.displays = displays
    }

    /// The window a command would act on, when there is one it may move.
    func movableFrontWindow() -> SnapWindow? {
        guard mover.isTrusted, let window = mover.frontWindow(), mayMove(window) else { return nil }
        return window
    }

    private func mayMove(_ window: SnapWindow) -> Bool {
        window.isMovable && !ignoredApps.contains(window.appID ?? "")
    }

    func perform(_ command: SnapCommand) -> SnapOutcome {
        guard mover.isTrusted else { return .noPermission }
        guard let window = mover.frontWindow() else { return .noWindow }
        guard mayMove(window) else { return .ignored }

        if command == .restore {
            guard let previous = previousFrames.removeValue(forKey: window.id) else { return .unchanged }
            mover.setFrame(previous, of: window)
            return .restored
        }
        guard let target = SnapGeometry.target(for: command, window: window.frame, displays: displays(), gap: gap),
              target != window.frame
        else { return .unchanged }
        return place(window, at: target, from: window.frame)
    }

    /// Puts a window on a frame chosen by dragging. `original` is the frame it had before the drag began.
    @discardableResult
    func place(_ window: SnapWindow, at frame: CGRect, from original: CGRect) -> SnapOutcome {
        if previousFrames[window.id] == nil {
            previousFrames[window.id] = original
        }
        mover.setFrame(frame, of: window)
        return .placed
    }
}
