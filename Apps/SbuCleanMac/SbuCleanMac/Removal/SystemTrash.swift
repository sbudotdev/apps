import Foundation

/// The real Trash of the Mac. It never deletes: a volume without a Trash is an error.
nonisolated struct SystemTrash: FileTrashing {
    func stamp(of url: URL) -> FileStamp? {
        // A URL remembers what it read: without this, a file changed since the scan looks unchanged.
        var url = url
        url.removeAllCachedResourceValues()
        guard let values = try? url.resourceValues(forKeys: [.fileSizeKey, .contentModificationDateKey]),
              let size = values.fileSize else { return nil }

        return FileStamp(byteSize: Int64(size), modified: values.contentModificationDate)
    }

    func trash(_ url: URL) throws {
        do {
            try FileManager.default.trashItem(at: url, resultingItemURL: nil)
        } catch let error as CocoaError where error.code == .featureUnsupported {
            throw TrashError.noTrash
        }
    }
}
