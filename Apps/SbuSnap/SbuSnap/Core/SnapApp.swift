/// An app, as the list of ignored apps keeps it.
nonisolated struct SnapApp: Codable, Hashable, Identifiable, Sendable {
    /// The bundle identifier.
    var id: String
    var name: String
}
