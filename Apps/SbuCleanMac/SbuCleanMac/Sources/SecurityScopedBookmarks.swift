import Foundation

/// App-scoped security bookmarks of the sandbox.
nonisolated struct SecurityScopedBookmarks: BookmarkKeeping {
    func bookmark(for url: URL) throws -> Data {
        // A folder from the system panel opens only between these calls; held until the source is removed.
        _ = url.startAccessingSecurityScopedResource()
        return try url.bookmarkData(options: .withSecurityScope, includingResourceValuesForKeys: nil, relativeTo: nil)
    }

    func open(_ bookmark: Data) -> URL? {
        var isStale = false
        guard let url = try? URL(resolvingBookmarkData: bookmark, options: .withSecurityScope, relativeTo: nil, bookmarkDataIsStale: &isStale),
              url.startAccessingSecurityScopedResource() else { return nil }
        guard (try? url.checkResourceIsReachable()) == true else {
            url.stopAccessingSecurityScopedResource()
            return nil
        }
        return url
    }

    func close(_ url: URL) {
        url.stopAccessingSecurityScopedResource()
    }
}
