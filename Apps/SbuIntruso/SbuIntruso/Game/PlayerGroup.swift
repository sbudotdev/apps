import Foundation

/// A saved table: its players in order and its settings.
nonisolated struct PlayerGroup: Codable, Equatable, Identifiable, Sendable {
    var id = UUID()
    var name: String
    var players: [String]
    var settings: RoundSettings
}
