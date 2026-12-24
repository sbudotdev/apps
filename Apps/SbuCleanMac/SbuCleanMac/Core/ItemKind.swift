/// What an item is: images are compared by content and by look, everything else by content only.
nonisolated enum ItemKind: String, Codable, Sendable {
    case image
    case video
    /// Any other file, compared only when the user asks for every file.
    case other
}
