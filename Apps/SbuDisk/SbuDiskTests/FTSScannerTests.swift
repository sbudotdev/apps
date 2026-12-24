import Foundation
import Testing
@testable import SbuDisk

/// The real scanner on a folder the test builds and removes.
struct FTSScannerTests {
    private let folder: URL

    init() throws {
        folder = FileManager.default.temporaryDirectory.appending(path: "SbuDiskTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    private func write(_ bytes: Int, to path: String) throws -> Int64 {
        let url = folder.appending(path: path)
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(repeating: 7, count: bytes).write(to: url)
        return Int64(try url.resourceValues(forKeys: [.totalFileAllocatedSizeKey]).totalFileAllocatedSize ?? 0)
    }

    private func scan() async throws -> ScanResult {
        defer { try? FileManager.default.removeItem(at: folder) }
        return try await FTSScanner().scan(folder) { _ in }
    }

    @Test func sizesSumUpTheTreeLargestFirst() async throws {
        let big = try write(300_000, to: "a/big.bin")
        let small = try write(10_000, to: "a/small.bin")
        let other = try write(50_000, to: "b/deep/other.bin")
        let result = try await scan()

        #expect(result.root.size == big + small + other)
        #expect(result.root.children.map(\.name) == ["a", "b"])
        #expect(result.root.children[0].children.map(\.name) == ["big.bin", "small.bin"])
        #expect(result.root.children[0].children.map(\.size) == [big, small])
        #expect(result.root.children[1].children[0].kind == .folder)
        // Root, a, b, deep and three files.
        #expect(result.itemCount == 7)
        #expect(result.root.itemCount == 7)
        #expect(result.unreadableCount == 0)
    }

    @Test func aFileWithTwoHardLinksIsCountedOnce() async throws {
        let size = try write(200_000, to: "one.bin")
        try FileManager.default.linkItem(at: folder.appending(path: "one.bin"), to: folder.appending(path: "two.bin"))
        let result = try await scan()

        #expect(result.root.size == size)
        #expect(result.root.children.count == 2)
        #expect(Set(result.root.children.map(\.size)) == [size, 0])
    }

    @Test func aSymbolicLinkIsNotFollowed() async throws {
        let size = try write(100_000, to: "real/file.bin")
        try FileManager.default.createSymbolicLink(at: folder.appending(path: "link"), withDestinationURL: folder.appending(path: "real"))
        let result = try await scan()

        let link = try #require(result.root.children.first { $0.name == "link" })
        #expect(link.kind == .symbolicLink)
        #expect(link.children.isEmpty)
        #expect(result.root.size == size + link.size)
    }

    @Test func aPackageIsOneItemThatKeepsItsContents() async throws {
        let size = try write(120_000, to: "Thing.app/Contents/MacOS/thing")
        let result = try await scan()

        let package = try #require(result.root.children.first)
        #expect(package.kind == .package)
        #expect(package.size == size)
        #expect(package.canBeEntered)
        #expect(package.children.first?.name == "Contents")
    }

    @Test func aFolderWithoutPermissionIsUnreadableAndTheScanGoesOn() async throws {
        _ = try write(40_000, to: "closed/secret.bin")
        let open = try write(60_000, to: "open/file.bin")
        let closed = folder.appending(path: "closed")
        try FileManager.default.setAttributes([.posixPermissions: 0o000], ofItemAtPath: closed.path(percentEncoded: false))
        defer { try? FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: closed.path(percentEncoded: false)) }
        let result = try await FTSScanner().scan(folder) { _ in }
        try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: closed.path(percentEncoded: false))
        try FileManager.default.removeItem(at: folder)

        let node = try #require(result.root.children.first { $0.name == "closed" })
        #expect(node.kind == .unreadable)
        #expect(node.size == 0)
        #expect(result.unreadableCount == 1)
        #expect(result.root.size == open)
    }

    @Test func hiddenItemsAreMarked() async throws {
        _ = try write(10, to: ".dot")
        _ = try write(10, to: "plain")
        let result = try await scan()

        #expect(result.root.children.first { $0.name == ".dot" }?.isHidden == true)
        #expect(result.root.children.first { $0.name == "plain" }?.isHidden == false)
    }

    @Test func progressReportsEveryItemAtTheEnd() async throws {
        _ = try write(10, to: "a")
        _ = try write(10, to: "b")
        let last = LockedBox(ScanProgress())
        let result = try await FTSScanner().scan(folder) { last.value = $0 }
        try FileManager.default.removeItem(at: folder)

        #expect(last.value.items == 3)
        #expect(last.value.size == result.root.size)
    }

    @Test func aMissingFolderIsUnreachable() async throws {
        try FileManager.default.removeItem(at: folder)
        await #expect(throws: ScanError.unreachable) {
            try await FTSScanner().scan(folder) { _ in }
        }
    }

    @Test func aCancelledScanThrows() async throws {
        for index in 0..<50 { _ = try write(1, to: "f\(index)") }
        let folder = folder
        let task = Task { try await FTSScanner().scan(folder) { _ in } }
        task.cancel()
        await #expect(throws: CancellationError.self) { try await task.value }
        try FileManager.default.removeItem(at: folder)
    }
}
