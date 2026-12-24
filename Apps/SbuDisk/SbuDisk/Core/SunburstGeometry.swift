import CoreGraphics

/// Where the rings of the map are: a disc for the current folder, then `depth` rings of equal width.
nonisolated struct SunburstGeometry: Sendable, Equatable {
    var radius: CGFloat
    var depth: Int

    /// The share of the radius taken by the disc at the centre.
    static let centreShare: CGFloat = 0.24

    var centreRadius: CGFloat {
        radius * Self.centreShare
    }

    private var ringWidth: CGFloat {
        (radius - centreRadius) / CGFloat(max(depth, 1))
    }

    /// The inner and outer radius of ring `level` (1 is the innermost).
    func ring(_ level: Int) -> (inner: CGFloat, outer: CGFloat) {
        (centreRadius + ringWidth * CGFloat(level - 1), centreRadius + ringWidth * CGFloat(level))
    }

    /// What is under a point given from the centre: 0 is the disc, 1...depth a ring, `nil` outside.
    func level(at offset: CGSize) -> Int? {
        let distance = (offset.width * offset.width + offset.height * offset.height).squareRoot()
        if distance <= centreRadius { return 0 }
        guard distance < radius, ringWidth > 0 else { return nil }
        return min(Int((distance - centreRadius) / ringWidth) + 1, depth)
    }

    /// The angle of a point given from the centre, in turns clockwise from twelve o'clock.
    static func turn(at offset: CGSize) -> Double {
        let turn = atan2(Double(offset.width), Double(-offset.height)) / (2 * .pi)
        return turn < 0 ? turn + 1 : turn
    }
}
