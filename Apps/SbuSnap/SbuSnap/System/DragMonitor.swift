import AppKit

/// Feeds the mouse to the drag coordinator while the button is down, in any app.
final class DragMonitor {
    private let coordinator: DragCoordinator
    private var monitor: Any?

    init(coordinator: DragCoordinator) {
        self.coordinator = coordinator
    }

    func start() {
        guard monitor == nil else { return }
        // Mouse events of other apps need no permission; only keys do.
        monitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDragged, .leftMouseUp]) { [weak self] event in
            let isUp = event.type == .leftMouseUp
            MainActor.assumeIsolated {
                guard let self else { return }
                if isUp {
                    self.coordinator.dropped()
                } else if let point = CGEvent(source: nil)?.location {
                    // Core Graphics gives the pointer from the top left of the main display, as Accessibility does.
                    self.coordinator.dragged(to: point)
                }
            }
        }
    }
}
