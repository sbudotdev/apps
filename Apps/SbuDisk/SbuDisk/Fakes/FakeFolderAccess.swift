import Foundation

/// Folder access that always says yes, or always no.
struct FakeFolderAccess: FolderAccess {
    var allows = true
    var picked: URL? = URL(filePath: "/Users/giulia/Movies")

    func access(to url: URL, named name: String) async -> URL? { allows ? url : nil }
    func pickFolder() async -> URL? { allows ? picked : nil }
    func remember(_ url: URL) {}
}
