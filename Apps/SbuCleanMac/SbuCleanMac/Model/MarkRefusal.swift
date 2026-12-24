/// Why a photo could not be marked.
nonisolated enum MarkRefusal: Equatable, Sendable {
    /// It is the last one of its group still kept.
    case lastOfGroup
    case locked
}
