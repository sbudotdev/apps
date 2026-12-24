import Foundation

/// The Trash of the system.
nonisolated struct SystemTrasher: FileTrashing {
    func trash(_ url: URL) throws {
        try FileManager.default.trashItem(at: url, resultingItemURL: nil)
    }
}
