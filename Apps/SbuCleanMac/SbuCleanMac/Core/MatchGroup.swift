/// A group of identical or similar items: at least two, oldest first.
nonisolated struct MatchGroup: Identifiable, Hashable, Sendable {
    var kind: MatchKind
    var members: [String]

    /// The first member's identifier, which also names the group.
    var id: String {
        members[0]
    }
}
