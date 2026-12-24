import Foundation

/// What can be put aside. System folders, the folders every Mac needs and Sbu Disk itself never can.
nonisolated struct CollectPolicy: Sendable {
    /// The running app's bundle.
    var appPath: String
    /// The user's home folder.
    var homePath: String

    /// Everything inside these belongs to the system.
    private static let systemTrees = ["/System", "/Library", "/usr", "/bin", "/sbin", "/private", "/etc", "/var", "/tmp", "/cores", "/dev"]
    /// These hold the user's things: their contents can go, they cannot.
    private static let fixedFolders = ["/", "/Applications", "/Users", "/Users/Shared", "/Volumes"]
    private static let homeFolders = ["", "/Library", "/Desktop", "/Documents", "/Downloads", "/Movies", "/Music", "/Pictures", "/Public", "/Applications"]

    /// Whether the item at `path` may be collected.
    /// - Parameters:
    ///   - path: The item's full path.
    ///   - kind: Hidden space is not a file; an unreadable folder cannot be moved.
    ///   - isScanRoot: The folder the map was made for stays.
    func canCollect(path: String, kind: DiskNode.Kind, isScanRoot: Bool = false) -> Bool {
        guard !isScanRoot, kind != .hiddenSpace, kind != .unreadable else { return false }
        if Self.fixedFolders.contains(path) || Self.homeFolders.contains(where: { homePath + $0 == path }) { return false }
        // Another user's home.
        if path.hasPrefix("/Users/"), !path.dropFirst("/Users/".count).contains("/") { return false }
        if Self.systemTrees.contains(where: { Self.isInside(path, $0) }) { return false }
        // The app itself, anything in it, and any folder that holds it.
        return !Self.isInside(path, appPath) && !Self.isInside(appPath, path)
    }

    private static func isInside(_ path: String, _ folder: String) -> Bool {
        path == folder || path.hasPrefix(folder + "/")
    }
}
