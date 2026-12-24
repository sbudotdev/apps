/// One arc of the map.
nonisolated struct SunburstSegment: Sendable, Equatable {
    enum Content: Sendable, Equatable {
        /// An item of the tree.
        case node(UInt32)
        /// The items of one folder too small to draw, gathered in one arc.
        case smaller(count: Int)
    }

    var content: Content
    var name: String
    var kind: DiskNode.Kind
    var size: Int64
    /// The ring: 1 is the contents of the folder at the centre.
    var level: Int
    /// Where the arc starts and ends, in turns from 0 to 1, clockwise from twelve o'clock.
    var start: Double
    var end: Double
    /// The index of the segment of the folder this one is in; `nil` on the first ring.
    var parent: Int?

    var nodeID: UInt32? {
        if case .node(let id) = content { id } else { nil }
    }
}
