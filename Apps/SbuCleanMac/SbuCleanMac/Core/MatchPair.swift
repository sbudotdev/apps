/// Two items found alike by the scan, with how far apart they are.
///
/// The scan computes the pairs once; every regrouping after it only reads them.
nonisolated struct MatchPair: Hashable, Sendable {
    var first: String
    var second: String
    /// The distance between the two feature prints; zero for an exact pair.
    var distance: Float
    /// The same content: same bytes, or the same pixels with different metadata.
    var isExact: Bool
}
