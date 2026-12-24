/// Whether a group holds copies of one picture or pictures that look alike.
nonisolated enum MatchKind: String, CaseIterable, Hashable, Sendable {
    case identical
    case similar
}
