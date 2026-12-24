/// Which kinds of file a scan reads besides photos.
nonisolated struct Formats: Codable, Equatable, Sendable {
    var includesRAW = true
    var includesVideos = true
    /// Every other file too, compared by content only.
    var includesEveryFile = false
}
