/// Question mode: everyone answers `crew`, the impostor answers `impostor`, whose answer is of the same kind.
nonisolated struct QuestionPair: Codable, Hashable, Sendable {
    var id: String
    var crew: String
    var impostor: String
}
