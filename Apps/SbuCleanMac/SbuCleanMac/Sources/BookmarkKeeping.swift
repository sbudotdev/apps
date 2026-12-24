import Foundation

/// Keeps access to the folders the user chose across launches. `SecurityScopedBookmarks` is the real one.
nonisolated protocol BookmarkKeeping: Sendable {
    func bookmark(for url: URL) throws -> Data
    /// The folder behind a bookmark, with access started; `nil` when it is gone.
    func open(_ bookmark: Data) -> URL?
    func close(_ url: URL)
}
