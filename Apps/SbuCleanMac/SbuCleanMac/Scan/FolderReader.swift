import Foundation
import UniformTypeIdentifiers

/// Lists the files of a folder and its subfolders that a scan reads.
nonisolated enum FolderReader {
    private static let keys: Set<URLResourceKey> = [.isRegularFileKey, .fileSizeKey, .contentModificationDateKey, .creationDateKey, .contentTypeKey]

    /// Hidden files and the inside of packages (an app, a Photos library) are left alone.
    static func items(in folder: URL, sourceID: UUID, formats: Formats) -> [PhotoItem] {
        guard let enumerator = FileManager.default.enumerator(
            at: folder,
            includingPropertiesForKeys: Array(keys),
            options: [.skipsHiddenFiles, .skipsPackageDescendants]
        ) else { return [] }

        var items: [PhotoItem] = []
        for case let url as URL in enumerator {
            guard let values = try? url.resourceValues(forKeys: keys), values.isRegularFile == true,
                  let kind = kind(of: values.contentType, formats: formats) else { continue }

            let isRAW = values.contentType?.conforms(to: .rawImage) ?? false
            guard formats.includesRAW || !isRAW else { continue }

            var item = PhotoItem(
                id: url.path(percentEncoded: false),
                location: .file(url),
                sourceID: sourceID,
                name: url.lastPathComponent,
                folder: url.deletingLastPathComponent().path(percentEncoded: false)
            )
            item.byteSize = Int64(values.fileSize ?? 0)
            item.captureDate = values.creationDate
            item.modificationDate = values.contentModificationDate
            item.isRAW = isRAW
            item.kind = kind
            items.append(item)
        }
        return items
    }

    static func kind(of type: UTType?, formats: Formats) -> ItemKind? {
        if let type, type.conforms(to: .image) {
            return .image
        }
        if let type, type.conforms(to: .movie) {
            return formats.includesVideos || formats.includesEveryFile ? .video : nil
        }
        return formats.includesEveryFile ? .other : nil
    }
}
