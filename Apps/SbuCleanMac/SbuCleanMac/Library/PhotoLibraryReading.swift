import CoreGraphics
import Foundation

/// The Photos library as the app needs it. `PhotoKitLibrary` is the real one.
nonisolated protocol PhotoLibraryReading: Sendable {
    func access() -> LibraryAccess
    func requestAccess() async -> LibraryAccess
    /// Every photo and video of the library.
    func items(sourceID: UUID) async -> [PhotoItem]
    /// The picture the Mac has for an item, about `side` pixels on its longer side. Never downloads.
    func image(for identifier: String, side: Int) async -> CGImage?
    /// The identifiers still in the library.
    func existing(_ identifiers: [String]) async -> Set<String>
    /// Deletes through Photos, which asks the user and keeps the items 30 days in Recently Deleted.
    func delete(_ identifiers: [String]) async throws
}
