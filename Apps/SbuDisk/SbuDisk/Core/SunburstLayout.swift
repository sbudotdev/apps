/// The geometry of the map: pure angles, no drawing.
nonisolated enum SunburstLayout {
    /// The arcs for the contents of `node`, ring by ring.
    ///
    /// Each folder's arc is split among its children by size, so the children's arcs always sum to
    /// the parent's. Children under `minArc` are gathered in one last arc, "elementi più piccoli",
    /// which keeps the sum exact and the work bounded: a folder with a million small files costs
    /// one segment. Packages and unreadable folders are one arc with nothing outside.
    /// - Parameters:
    ///   - node: The folder at the centre.
    ///   - depth: How many rings to lay out.
    ///   - minArc: The smallest arc worth drawing, in turns.
    ///   - collector: What was put aside: left out, and taken off its folders' sizes.
    static func segments(for node: DiskNode, depth: Int, minArc: Double, collector: Collector = Collector()) -> [SunburstSegment] {
        var segments: [SunburstSegment] = []
        add(childrenOf: node, from: 0, to: 1, level: 1, parent: nil, depth: depth, minArc: minArc, collector: collector, to: &segments)
        return segments
    }

    private static func add(
        childrenOf node: DiskNode, from start: Double, to end: Double, level: Int, parent: Int?,
        depth: Int, minArc: Double, collector: Collector, to segments: inout [SunburstSegment]
    ) {
        let total = collector.size(of: node)
        guard total > 0, level <= depth else { return }
        let children = collector.children(of: node)
        var consumed: Int64 = 0
        var cursor = start
        for (index, child) in children.enumerated() {
            let size = collector.size(of: child)
            let last = index == children.count - 1
            // The last arc ends on the parent's end exactly, whatever the rounding before it.
            let childEnd = last ? end : start + (end - start) * Double(consumed + size) / Double(total)
            guard childEnd - cursor >= minArc else {
                // Only empty files left: no arc to draw, and the arcs before already reach the end.
                guard total > consumed else { return }
                segments.append(SunburstSegment(
                    content: .smaller(count: children.count - index), name: "", kind: .file, size: total - consumed,
                    level: level, start: cursor, end: end, parent: parent
                ))
                return
            }
            segments.append(SunburstSegment(content: .node(child.id), name: child.name, kind: child.kind, size: size, level: level, start: cursor, end: childEnd, parent: parent))
            if child.kind == .folder {
                add(childrenOf: child, from: cursor, to: childEnd, level: level + 1, parent: segments.count - 1, depth: depth, minArc: minArc, collector: collector, to: &segments)
            }
            consumed += size
            cursor = childEnd
        }
    }

    /// The segment of ring `level` under the angle `turn` (0 to 1), if any.
    static func index(in segments: [SunburstSegment], level: Int, turn: Double) -> Int? {
        segments.firstIndex { $0.level == level && $0.start <= turn && turn < $0.end }
    }

    /// The ids from the first ring down to the segment at `index`.
    static func path(to index: Int, in segments: [SunburstSegment]) -> [UInt32] {
        var path: [UInt32] = []
        var current: Int? = index
        while let here = current {
            if let id = segments[here].nodeID { path.insert(id, at: 0) }
            current = segments[here].parent
        }
        return path
    }
}
