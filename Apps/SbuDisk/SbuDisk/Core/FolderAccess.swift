import Foundation

/// Permission to read a folder. In the sandbox it comes from the open panel; behind this protocol
/// so tests never open one.
protocol FolderAccess {
    /// A URL the app can read for `url`: remembered from last time, or asked for in the open panel,
    /// which calls it `name`. `nil` when the user says no.
    func access(to url: URL, named name: String) async -> URL?
    /// Any folder the user picks. `nil` when the user cancels.
    func pickFolder() async -> URL?
    /// Keeps a folder the user dropped on the window, for the next launch.
    func remember(_ url: URL)
}
