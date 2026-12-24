import CoreGraphics

/// One position a window can take. Coordinates have the origin at the top left, as Accessibility gives them.
nonisolated enum SnapCommand: String, CaseIterable, Codable, Sendable, Identifiable {
    case leftHalf, rightHalf, topHalf, bottomHalf
    case topLeft, topRight, bottomLeft, bottomRight
    case leftThird, centerThird, rightThird
    case leftTwoThirds, centerTwoThirds, rightTwoThirds
    case topLeftSixth, topCenterSixth, topRightSixth, bottomLeftSixth, bottomCenterSixth, bottomRightSixth
    case maximize, center, restore, nextDisplay, previousDisplay

    var id: Self { self }

    /// The part of the visible area the command takes, as fractions; `nil` when the frame depends on the window.
    var unit: CGRect? {
        let third = 1.0 / 3
        return switch self {
        case .leftHalf: CGRect(x: 0, y: 0, width: 0.5, height: 1)
        case .rightHalf: CGRect(x: 0.5, y: 0, width: 0.5, height: 1)
        case .topHalf: CGRect(x: 0, y: 0, width: 1, height: 0.5)
        case .bottomHalf: CGRect(x: 0, y: 0.5, width: 1, height: 0.5)
        case .topLeft: CGRect(x: 0, y: 0, width: 0.5, height: 0.5)
        case .topRight: CGRect(x: 0.5, y: 0, width: 0.5, height: 0.5)
        case .bottomLeft: CGRect(x: 0, y: 0.5, width: 0.5, height: 0.5)
        case .bottomRight: CGRect(x: 0.5, y: 0.5, width: 0.5, height: 0.5)
        case .leftThird: CGRect(x: 0, y: 0, width: third, height: 1)
        case .centerThird: CGRect(x: third, y: 0, width: third, height: 1)
        case .rightThird: CGRect(x: 2 * third, y: 0, width: third, height: 1)
        case .leftTwoThirds: CGRect(x: 0, y: 0, width: 2 * third, height: 1)
        case .centerTwoThirds: CGRect(x: third / 2, y: 0, width: 2 * third, height: 1)
        case .rightTwoThirds: CGRect(x: third, y: 0, width: 2 * third, height: 1)
        case .topLeftSixth: CGRect(x: 0, y: 0, width: third, height: 0.5)
        case .topCenterSixth: CGRect(x: third, y: 0, width: third, height: 0.5)
        case .topRightSixth: CGRect(x: 2 * third, y: 0, width: third, height: 0.5)
        case .bottomLeftSixth: CGRect(x: 0, y: 0.5, width: third, height: 0.5)
        case .bottomCenterSixth: CGRect(x: third, y: 0.5, width: third, height: 0.5)
        case .bottomRightSixth: CGRect(x: 2 * third, y: 0.5, width: third, height: 0.5)
        case .maximize: CGRect(x: 0, y: 0, width: 1, height: 1)
        case .center, .restore, .nextDisplay, .previousDisplay: nil
        }
    }

    /// Thirds, two thirds and sixths are columns on a wide display and rows on a vertical one.
    private var turnsOnVerticalDisplay: Bool {
        switch self {
        case .leftThird, .centerThird, .rightThird, .leftTwoThirds, .centerTwoThirds, .rightTwoThirds,
             .topLeftSixth, .topCenterSixth, .topRightSixth, .bottomLeftSixth, .bottomCenterSixth, .bottomRightSixth:
            true
        default:
            false
        }
    }

    /// The frame on a display's visible area, on whole points; `nil` when the frame depends on the window.
    /// - Parameter gap: Space left at the screen edges and between two windows placed side by side.
    func frame(in visibleFrame: CGRect, gap: CGFloat = 0) -> CGRect? {
        guard var unit else { return nil }
        if turnsOnVerticalDisplay, visibleFrame.height > visibleFrame.width {
            unit = CGRect(x: unit.minY, y: unit.minX, width: unit.height, height: unit.width)
        }
        return Self.frame(unit: unit, in: visibleFrame, gap: gap)
    }

    /// Neighbours share the rounded edge, so two halves or three thirds never overlap or leave a line.
    static func frame(unit: CGRect, in visibleFrame: CGRect, gap: CGFloat = 0) -> CGRect {
        func edge(_ fraction: CGFloat, origin: CGFloat, length: CGFloat, inward: CGFloat) -> CGFloat {
            // The whole gap at the screen edge, half of it where another window may sit.
            let isScreenEdge = abs(fraction) < 0.001 || abs(fraction - 1) < 0.001
            return ((origin + fraction * length).rounded() + inward * (isScreenEdge ? gap : gap / 2)).rounded()
        }
        let minX = edge(unit.minX, origin: visibleFrame.minX, length: visibleFrame.width, inward: 1)
        let maxX = edge(unit.maxX, origin: visibleFrame.minX, length: visibleFrame.width, inward: -1)
        let minY = edge(unit.minY, origin: visibleFrame.minY, length: visibleFrame.height, inward: 1)
        let maxY = edge(unit.maxY, origin: visibleFrame.minY, length: visibleFrame.height, inward: -1)
        return CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
    }
}
