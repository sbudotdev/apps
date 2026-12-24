import Foundation

/// Folder access that always says yes, or always no.
struct FakeFolderAccess: FolderAccess {
    var allows = true
    var picked: URL? = URL(filePath: "/Users/giulia/Movies")
    /// The user picks `picked` in the panel even when asked for a volume.
    var picksAnotherFolder = false

    func access(to url: URL, named name: String) async -> URL? { allows ? (picksAnotherFolder ? picked : url) : nil }
    func pickFolder() async -> URL? { allows ? picked : nil }
    func remember(_ url: URL) {}
}
