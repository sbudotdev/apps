import Foundation

/// A category the person wrote, stored on the device and played like the bundled ones.
nonisolated struct CustomCategory: Codable, Hashable, Identifiable, Sendable {
    static let minimumWords = 10

    var id = UUID()
    var name: String
    var words: [Word]
}
