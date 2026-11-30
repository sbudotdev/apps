/// Dynamic time warping between two feature sequences, inside a Sakoe-Chiba band
/// so an imitation can be slower or faster without matching any frame to any other.
nonisolated enum DTW {
    /// The mean Euclidean distance between aligned frames along the cheapest path, or nil if a sequence is empty.
    /// `band` is the band's half-width as a share of the longer sequence; it widens to fit the length difference.
    static func distance(_ a: [[Float]], _ b: [[Float]], band: Double = 0.2) -> Float? {
        guard !a.isEmpty, !b.isEmpty else { return nil }
        let n = a.count, m = b.count
        let width = max(abs(n - m), Int(band * Double(max(n, m))))
        let infinity = Float.greatestFiniteMagnitude
        // cost and path length of the best path ending at (i, j); one row at a time.
        var previous = [(cost: Float, steps: Int)](repeating: (infinity, 0), count: m + 1)
        previous[0] = (0, 0)
        for i in 1...n {
            var current = [(cost: Float, steps: Int)](repeating: (infinity, 0), count: m + 1)
            let center = Int(Double(i) * Double(m) / Double(n))
            for j in max(1, center - width)...min(m, center + width) {
                let best = [previous[j - 1], previous[j], current[j - 1]].min { $0.cost < $1.cost }!
                guard best.cost < infinity else { continue }
                current[j] = (best.cost + euclidean(a[i - 1], b[j - 1]), best.steps + 1)
            }
            previous = current
        }
        let end = previous[m]
        return end.cost < infinity ? end.cost / Float(end.steps) : nil
    }

    private static func euclidean(_ x: [Float], _ y: [Float]) -> Float {
        var sum: Float = 0
        for k in x.indices { sum += (x[k] - y[k]) * (x[k] - y[k]) }
        return sum.squareRoot()
    }
}
