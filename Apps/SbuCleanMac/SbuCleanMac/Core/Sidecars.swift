import Foundation

/// Finds the sidecar files that would stay behind when their RAW goes: same name, `.xmp`.
///
/// Sidecars are not processed in this version; the review screen only lists them.
nonisolated enum Sidecars {
    static func leftBehind(by items: [PhotoItem]) -> [URL] {
        items.compactMap { item in
            guard item.isRAW, let url = item.fileURL else { return nil }

            let sidecar = url.deletingPathExtension().appendingPathExtension("xmp")
            return FileManager.default.fileExists(atPath: sidecar.path(percentEncoded: false)) ? sidecar : nil
        }
    }
}
