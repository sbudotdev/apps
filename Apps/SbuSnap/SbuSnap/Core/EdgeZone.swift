import CoreGraphics

/// What a pointer position proposes while a window is dragged.
nonisolated struct EdgeZone: Equatable, Sendable {
    var command: SnapCommand
    /// Index of the display the frame is for.
    var display: Int
    /// The edge is shared with another display: the window may be crossing.
    var isShared: Bool
    /// The third of the bottom edge under the pointer, 0 to 2: sliding to the next one proposes two thirds.
    var bottomThird: Int?

    /// How close to the edge the pointer must be.
    static let thickness: CGFloat = 6
    /// How far a corner reaches along its two edges.
    static let cornerLength: CGFloat = 96

    /// - Parameters:
    ///   - point: The pointer, origin at the top left of the main display.
    ///   - bottomStart: The third of the bottom edge where the pointer first arrived, if it is still on that edge.
    static func zone(
        for point: CGPoint, in displays: [Display], settings: EdgeSettings = EdgeSettings(), bottomStart: Int? = nil
    ) -> EdgeZone? {
        guard settings.isOn, let index = displays.firstIndex(where: { $0.frame.contains(point) }) else { return nil }
        let frame = displays[index].frame
        let onLeft = point.x < frame.minX + thickness
        let onRight = point.x >= frame.maxX - thickness
        let onTop = point.y < frame.minY + thickness
        let onBottom = point.y >= frame.maxY - thickness
        guard onLeft || onRight || onTop || onBottom else { return nil }

        let others = displays.indices.filter { $0 != index }.map { displays[$0].frame }
        let isShared = others.contains { other in
            let besideRows = other.minY <= point.y && point.y < other.maxY
            let besideColumns = other.minX <= point.x && point.x < other.maxX
            return (onLeft && other.maxX == frame.minX && besideRows)
                || (onRight && other.minX == frame.maxX && besideRows)
                || (onTop && other.maxY == frame.minY && besideColumns)
                || (onBottom && other.minY == frame.maxY && besideColumns)
        }
        func zone(_ command: SnapCommand, bottomThird: Int? = nil) -> EdgeZone {
            EdgeZone(command: command, display: index, isShared: isShared, bottomThird: bottomThird)
        }

        let nearLeft = point.x < frame.minX + cornerLength
        let nearRight = point.x >= frame.maxX - cornerLength
        let nearTop = point.y < frame.minY + cornerLength
        let nearBottom = point.y >= frame.maxY - cornerLength
        if settings.corners {
            if (onLeft && nearTop) || (onTop && nearLeft) { return zone(.topLeft) }
            if (onRight && nearTop) || (onTop && nearRight) { return zone(.topRight) }
            if (onLeft && nearBottom) || (onBottom && nearLeft) { return zone(.bottomLeft) }
            if (onRight && nearBottom) || (onBottom && nearRight) { return zone(.bottomRight) }
        }
        if onLeft, settings.left { return zone(.leftHalf) }
        if onRight, settings.right { return zone(.rightHalf) }
        if onTop, settings.top { return zone(.maximize) }
        guard onBottom, settings.bottom else { return nil }

        let share = (point.x - frame.minX) / frame.width
        if displays[index].isUltraWide {
            // Six stretches, left to right: each column's top sixth, then its bottom one.
            let sixths: [SnapCommand] = [
                .topLeftSixth, .bottomLeftSixth, .topCenterSixth, .bottomCenterSixth, .topRightSixth, .bottomRightSixth,
            ]
            return zone(sixths[min(Int(share * 6), 5)])
        }
        let third = min(Int(share * 3), 2)
        let thirds: [SnapCommand] = [.leftThird, .centerThird, .rightThird]
        switch (min(bottomStart ?? third, third), max(bottomStart ?? third, third)) {
        case (0, 1): return zone(.leftTwoThirds, bottomThird: third)
        case (1, 2): return zone(.rightTwoThirds, bottomThird: third)
        case (0, 2): return zone(.maximize, bottomThird: third)
        default: return zone(thirds[third], bottomThird: third)
        }
    }
}
