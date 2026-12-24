import AppKit

/// Folder access through the open panel, remembered with security-scoped bookmarks in UserDefaults.
struct SandboxFolderAccess: FolderAccess {
    private static let key = "folderBookmarks"
    var defaults = UserDefaults.standard

    func access(to url: URL) async -> URL? {
        if let known = resolve(url) { return known }
        return await pick(startingAt: url, message: String(localized: "Scegli \(url.lastPathComponent.isEmpty ? url.path(percentEncoded: false) : url.lastPathComponent) per dare a Sbu Disk il permesso di leggerlo."))
    }

    func pickFolder() async -> URL? {
        await pick(startingAt: nil, message: String(localized: "Scegli la cartella da analizzare."))
    }

    func remember(_ url: URL) {
        guard let bookmark = try? url.bookmarkData(options: .withSecurityScope) else { return }
        var bookmarks = defaults.dictionary(forKey: Self.key) ?? [:]
        bookmarks[Self.key(for: url)] = bookmark
        defaults.set(bookmarks, forKey: Self.key)
    }

    /// One spelling per folder: "/Volumes/X/" and "/Volumes/X" are the same bookmark.
    static func key(for url: URL) -> String {
        let path = url.standardizedFileURL.path(percentEncoded: false)
        return path.count > 1 && path.hasSuffix("/") ? String(path.dropLast()) : path
    }

    private func resolve(_ url: URL) -> URL? {
        guard let bookmark = defaults.dictionary(forKey: Self.key)?[Self.key(for: url)] as? Data else { return nil }
        var isStale = false
        guard let resolved = try? URL(resolvingBookmarkData: bookmark, options: .withSecurityScope, bookmarkDataIsStale: &isStale),
              // Left open for the session: the map reads, previews and trashes inside it until the app quits.
              resolved.startAccessingSecurityScopedResource() else { return nil }
        if isStale { remember(resolved) }
        return resolved
    }

    private func pick(startingAt url: URL?, message: String) async -> URL? {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.directoryURL = url
        panel.message = message
        panel.prompt = String(localized: "Analizza")
        guard await panel.begin() == .OK, let picked = panel.url else { return nil }
        remember(picked)
        return picked
    }
}
