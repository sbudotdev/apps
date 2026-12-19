import Foundation

/// Where an export's files wait to be shared: a fresh folder each time, so no old file goes along.
nonisolated enum ExportFolder {
    /// Writes every file or none.
    static func write(_ files: [ExportFile], in parent: URL = .temporaryDirectory) throws -> [URL] {
        let folder = parent.appending(path: "export", directoryHint: .isDirectory)
        try? FileManager.default.removeItem(at: folder)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        do {
            return try files.map { file in
                let url = folder.appending(path: file.name)
                try Data(file.text.utf8).write(to: url, options: .atomic)
                return url
            }
        } catch {
            try? FileManager.default.removeItem(at: folder)
            throw error
        }
    }
}
