import CoreGraphics
import Foundation

/// Turns mouse events into a proposal while a window is dragged, and places the window when it is dropped.
final class DragCoordinator {
    /// Called after a dropped window took its frame.
    var onPlaced: (() -> Void)?

    private let engine: SnapEngine
    private let displays: () -> [Display]
    private let settings: () -> EdgeSettings
    private let preview: any PreviewShowing
    private let now: () -> TimeInterval

    private var tracker = DragTracker()
    /// The window in front when the drag began; `nil` inside when there is none to move.
    private var start: SnapWindow??
    /// The window is following the pointer: a drag by the title bar, not a resize or a drag inside it.
    private var isWindowDrag = false
    private var proposal: CGRect?
    private var recheck: Task<Void, Never>?

    init(
        engine: SnapEngine, displays: @escaping () -> [Display], settings: @escaping () -> EdgeSettings,
        preview: any PreviewShowing, now: @escaping () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }
    ) {
        self.engine = engine
        self.displays = displays
        self.settings = settings
        self.preview = preview
        self.now = now
    }

    /// - Parameter point: The pointer, origin at the top left of the main display.
    func dragged(to point: CGPoint) {
        recheck?.cancel()
        let settings = settings()
        guard settings.isOn else { return clearProposal() }
        if start == nil {
            start = .some(engine.movableFrontWindow())
        }
        let displays = displays()
        guard case let .some(.some(start)) = start,
              let (zone, wait) = tracker.update(point: point, time: now(), displays: displays, settings: settings)
        else { return clearProposal() }

        if !isWindowDrag {
            // Asked only on an edge, so a drag costs two Accessibility calls, not one per mouse event.
            guard let current = engine.movableFrontWindow(), current.id == start.id,
                  current.frame.size == start.frame.size, current.frame.origin != start.frame.origin
            else { return clearProposal() }
            isWindowDrag = true
        }
        guard wait == 0, let frame = zone.command.frame(in: displays[zone.display].visibleFrame, gap: engine.gap) else {
            clearProposal()
            // The pointer may rest without sending events: ask again when the wait is over.
            recheck = Task { [weak self] in
                try? await Task.sleep(for: .seconds(wait + 0.01))
                guard !Task.isCancelled else { return }
                self?.dragged(to: point)
            }
            return
        }
        proposal = frame
        preview.show(frame)
    }

    /// The button went up: a window on a proposal takes it, anything else stays where it was dropped.
    func dropped() {
        if let proposal, case let .some(.some(start)) = start {
            engine.place(start, at: proposal, from: start.frame)
            onPlaced?()
        }
        recheck?.cancel()
        clearProposal()
        start = nil
        isWindowDrag = false
        tracker = DragTracker()
    }

    private func clearProposal() {
        proposal = nil
        preview.hide()
    }
}
