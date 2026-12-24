import Foundation

/// Moves an item to the Trash. The only way Sbu Disk removes anything: never a direct delete.
nonisolated protocol FileTrashing: Sendable {
    func trash(_ url: URL) throws
}
