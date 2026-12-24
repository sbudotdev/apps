import CoreGraphics

/// Where a command puts a window, given the displays.
nonisolated enum SnapGeometry {
    /// The display that holds most of the window; the first one when the window is off every display.
    static func displayIndex(for window: CGRect, in displays: [Display]) -> Int? {
        guard !displays.isEmpty else { return nil }
        func area(_ display: Display) -> CGFloat {
            let overlap = display.frame.intersection(window)
            return overlap.isNull ? 0 : overlap.width * overlap.height
        }
        return displays.indices.max { area(displays[$0]) < area(displays[$1]) }
    }

    /// The frame `command` gives to a window; `nil` when there is nothing to do (restore, or one display only).
    static func target(for command: SnapCommand, window: CGRect, displays: [Display], gap: CGFloat = 0) -> CGRect? {
        guard let index = displayIndex(for: window, in: displays) else { return nil }
        let visible = displays[index].visibleFrame
        switch command {
        case .restore:
            return nil
        case .center:
            let size = CGSize(width: min(window.width, visible.width), height: min(window.height, visible.height))
            return CGRect(
                x: (visible.midX - size.width / 2).rounded(), y: (visible.midY - size.height / 2).rounded(),
                width: size.width, height: size.height)
        case .nextDisplay, .previousDisplay:
            guard displays.count > 1 else { return nil }
            let step = command == .nextDisplay ? 1 : displays.count - 1
            // The same share of the new visible area: a left half stays a left half.
            let unit = CGRect(
                x: (window.minX - visible.minX) / visible.width, y: (window.minY - visible.minY) / visible.height,
                width: window.width / visible.width, height: window.height / visible.height)
            return SnapCommand.frame(unit: unit, in: displays[(index + step) % displays.count].visibleFrame)
        default:
            return command.frame(in: visible, gap: gap)
        }
    }
}
