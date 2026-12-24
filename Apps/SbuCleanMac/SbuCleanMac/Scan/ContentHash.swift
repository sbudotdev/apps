import CryptoKit
import Foundation

/// The SHA-256 of a file, read in pieces so a large video never sits in memory.
nonisolated enum ContentHash {
    /// The hash of the whole file and how many bytes it covers; `nil` when the file cannot be
    /// opened or any read fails. A read error is never taken for the end of the file: a hash of
    /// half a file would make two different files look the same.
    static func digest(of url: URL) -> (hash: Data, byteCount: Int64)? {
        guard let handle = try? FileHandle(forReadingFrom: url) else { return nil }
        defer { try? handle.close() }

        var hasher = SHA256()
        var byteCount: Int64 = 0
        do {
            while let chunk = try handle.read(upToCount: 1 << 20), !chunk.isEmpty {
                hasher.update(data: chunk)
                byteCount += Int64(chunk.count)
            }
        } catch {
            return nil
        }
        return (Data(hasher.finalize()), byteCount)
    }

    /// The hash of an item's file, only when it covers exactly the bytes the scan listed: a file
    /// read short, or that grew or shrank meanwhile, has no hash and matches nothing.
    static func hash(ofWhole item: PhotoItem) -> Data? {
        guard let url = item.fileURL, let digest = digest(of: url), digest.byteCount == item.byteSize else { return nil }

        return digest.hash
    }
}
