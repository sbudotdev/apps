import Foundation

/// The file system as the removal needs it: is the file still the same, and move it to the Trash.
nonisolated protocol FileTrashing: Sendable {
    /// The file's size and date now; `nil` when it is not there.
    func stamp(of url: URL) -> FileStamp?
    /// Moves the file to the Trash. Throws `TrashError.noTrash` on a volume without one.
    func trash(_ url: URL) throws
}
