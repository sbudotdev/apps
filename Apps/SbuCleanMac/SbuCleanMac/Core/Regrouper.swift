import Foundation

/// Builds the groups from the pairs the scan found, for a matching level and a time gap.
///
/// It never compares pictures: it only reads the distances already computed, so moving the
/// level regroups at once.
nonisolated enum Regrouper {
    /// The farthest two feature prints can be and still look alike.
    ///
    /// Measured on the Mac with the 56 demo photos, as the scan reads them (448 pixels, Vision
    /// feature print revision 2): the same photo saved again as JPEG is within 0.14, cropped by
    /// 5% within 0.32, at half size within 0.47; two different photos are never closer than
    /// 0.64. The scan keeps no pair beyond this. `ThresholdTests` measures them again.
    static let maximumDistance: Float = 0.5
    /// 0.30: every re-saved copy, nine in ten of the lightly cropped ones, most half-size ones.
    static let defaultLevel = 0.6

    /// The distance allowed at a level from 0, identical only, to 1, the most similar.
    static func distance(atLevel level: Double) -> Float {
        Float(min(max(level, 0), 1)) * maximumDistance
    }

    /// Identical groups first, then similar ones; each in the order of its oldest member.
    ///
    /// Exact pairs always join. The others join when closer than the level allows and, with a
    /// time gap, taken within it; at level zero none of them does, however close. A group joined only by exact pairs is identical. An item is
    /// in one group at most.
    static func groups(items: [PhotoItem], pairs: [MatchPair], level: Double, gap: TimeGap) -> [MatchGroup] {
        let ordered = items.sorted { first, second in
            let firstDate = first.captureDate ?? .distantFuture
            let secondDate = second.captureDate ?? .distantFuture
            return firstDate == secondDate ? first.id < second.id : firstDate < secondDate
        }
        var indices: [String: Int] = [:]
        for (index, item) in ordered.enumerated() {
            indices[item.id] = index
        }
        let limit = distance(atLevel: level)
        var exact = UnionFind(count: ordered.count)
        var all = UnionFind(count: ordered.count)

        for pair in pairs {
            guard let first = indices[pair.first], let second = indices[pair.second] else { continue }

            if pair.isExact {
                exact.join(first, second)
                all.join(first, second)
            } else if limit > 0, pair.distance <= limit, isWithin(gap, ordered[first], ordered[second]) {
                all.join(first, second)
            }
        }

        var identical: [MatchGroup] = []
        var similar: [MatchGroup] = []
        for group in all.groups() {
            let root = exact.root(of: group[0])
            let members = group.map { ordered[$0].id }
            if group.allSatisfy({ exact.root(of: $0) == root }) {
                identical.append(MatchGroup(kind: .identical, members: members))
            } else {
                similar.append(MatchGroup(kind: .similar, members: members))
            }
        }
        return identical + similar
    }

    private static func isWithin(_ gap: TimeGap, _ first: PhotoItem, _ second: PhotoItem) -> Bool {
        guard let limit = gap.limit(forScreenshots: first.isScreenshot || second.isScreenshot) else { return true }
        guard let firstDate = first.captureDate, let secondDate = second.captureDate else { return false }

        return abs(firstDate.timeIntervalSince(secondDate)) <= limit
    }
}
