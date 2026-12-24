import Foundation

/// A place to look for duplicates: a folder or volume the user chose, or the Photos library.
nonisolated struct Source: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var kind: SourceKind
    /// Security-scoped, so the folder opens again after a relaunch. Folders only.
    var bookmark: Data?
    /// The folder's name and path when it was added, shown even when it is not found.
    var name: String
    var path: String
}
