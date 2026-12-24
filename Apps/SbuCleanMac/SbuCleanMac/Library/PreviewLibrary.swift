// Not behind DEBUG: the #Preview blocks that use it are compiled in Release too.
import CoreGraphics
import Foundation

/// An empty Photos library that never asks for permission, for previews.
nonisolated struct PreviewLibrary: PhotoLibraryReading {
    func access() -> LibraryAccess { .notAsked }
    func requestAccess() async -> LibraryAccess { .denied }
    func items(sourceID: UUID) async -> [PhotoItem] { [] }
    func image(for identifier: String, side: Int) async -> CGImage? { nil }
    func existing(_ identifiers: [String]) async -> Set<String> { [] }
    func delete(_ identifiers: [String]) async throws {}
}
