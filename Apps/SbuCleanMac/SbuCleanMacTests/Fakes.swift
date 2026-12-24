import CoreGraphics
import Foundation
import Synchronization
@testable import SbuClean

/// Describes pictures with the tiny grey descriptor, the same on every Mac, and counts the calls.
final class CountingDescriber: ImageDescribing, Sendable {
    private let calls = Mutex(0)

    var count: Int {
        calls.withLock { $0 }
    }

    nonisolated func analysis(of image: CGImage) -> ImageAnalysis? {
        calls.withLock { $0 += 1 }
        return ImageAnalysis(featurePrint: TinyImageDescriptor.describe(image), sharpness: ImageAnalyzer.sharpness(of: image), side: max(image.width, image.height))
    }
}

/// A Trash that is a folder of the test: nothing ever reaches the real one.
final class FakeTrash: FileTrashing, Sendable {
    let folder: URL
    /// `true` for a volume without a Trash.
    let hasNoTrash: Bool
    private let moved = Mutex<[URL]>([])

    var trashed: [URL] {
        moved.withLock { $0 }
    }

    init(folder: URL, hasNoTrash: Bool = false) {
        self.folder = folder
        self.hasNoTrash = hasNoTrash
    }

    nonisolated func stamp(of url: URL) -> FileStamp? {
        SystemTrash().stamp(of: url)
    }

    nonisolated func trash(_ url: URL) throws {
        guard !hasNoTrash else { throw TrashError.noTrash }

        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try FileManager.default.moveItem(at: url, to: folder.appending(path: UUID().uuidString + "-" + url.lastPathComponent))
        moved.withLock { $0.append(url) }
    }
}

/// A Photos library made of the items and pictures a test gives it.
final class FakeLibrary: PhotoLibraryReading, Sendable {
    struct Declined: Error {}

    private struct State {
        var access: LibraryAccess
        var items: [PhotoItem]
        var pictures: [String: CGImage]
        var deleted: [String] = []
        var declinesDeletion = false
    }

    private let state: Mutex<State>

    init(access: LibraryAccess = .allowed, items: [PhotoItem] = [], pictures: [String: CGImage] = [:], declinesDeletion: Bool = false) {
        state = Mutex(State(access: access, items: items, pictures: pictures, declinesDeletion: declinesDeletion))
    }

    var deleted: [String] {
        state.withLock { $0.deleted }
    }

    nonisolated func access() -> LibraryAccess {
        state.withLock { $0.access }
    }

    nonisolated func requestAccess() async -> LibraryAccess {
        state.withLock { state in
            if state.access == .notAsked {
                state.access = .allowed
            }
            return state.access
        }
    }

    nonisolated func items(sourceID: UUID) async -> [PhotoItem] {
        state.withLock { state in
            state.items.map { item in
                var item = item
                item.sourceID = sourceID
                return item
            }
        }
    }

    nonisolated func image(for identifier: String, side: Int) async -> CGImage? {
        state.withLock { $0.pictures[identifier] }
    }

    nonisolated func existing(_ identifiers: [String]) async -> Set<String> {
        state.withLock { state in
            Set(identifiers).intersection(state.items.compactMap(\.libraryIdentifier)).subtracting(state.deleted)
        }
    }

    nonisolated func delete(_ identifiers: [String]) async throws {
        try state.withLock { state in
            guard !state.declinesDeletion else { throw Declined() }

            state.deleted += identifiers
        }
    }
}

/// Bookmarks that are just the path, for folders of the test.
struct FakeBookmarks: BookmarkKeeping {
    nonisolated func bookmark(for url: URL) throws -> Data {
        Data(url.path(percentEncoded: false).utf8)
    }

    nonisolated func open(_ bookmark: Data) -> URL? {
        let url = URL(filePath: String(decoding: bookmark, as: UTF8.self), directoryHint: .isDirectory)
        return FileManager.default.fileExists(atPath: url.path(percentEncoded: false)) ? url : nil
    }

    nonisolated func close(_ url: URL) {}
}
