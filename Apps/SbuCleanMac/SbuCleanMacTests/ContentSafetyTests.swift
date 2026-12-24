import CryptoKit
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers
@testable import SbuClean

/// A false "identical" sends a photo to the Trash: what cannot be read whole is never a match.
struct ContentSafetyTests {
    let folder: URL

    init() throws {
        folder = try TestData.folder()
    }

    private func item(_ url: URL, bytes: Int64) -> PhotoItem {
        var item = PhotoItem(id: url.path(percentEncoded: false), location: .file(url), sourceID: TestData.source, name: url.lastPathComponent, folder: "")
        item.byteSize = bytes
        return item
    }

    /// Two frames in one file; the first is always the same picture.
    @discardableResult
    private func animation(_ name: String, secondSeed: UInt64) throws -> URL {
        let url = folder.appending(path: name)
        let destination = try #require(CGImageDestinationCreateWithURL(url as CFURL, UTType.gif.identifier as CFString, 2, nil))
        CGImageDestinationAddImage(destination, TestData.picture(seed: 1, width: 64, height: 48), nil)
        CGImageDestinationAddImage(destination, TestData.picture(seed: secondSeed, width: 64, height: 48), nil)
        #expect(CGImageDestinationFinalize(destination))
        return url
    }

    // MARK: - Memory

    @Test func aPictureOverTheLimitIsNotDecoded() throws {
        let url = try TestData.write(TestData.picture(seed: 1), to: folder.appending(path: "a.png"))
        #expect(ImageFile.pixelHash(at: url) != nil)
        #expect(ImageFile.pixelHash(at: url, maximumPixels: 320 * 240) != nil)
        #expect(ImageFile.pixelHash(at: url, maximumPixels: 320 * 240 - 1) == nil)
    }

    @Test(arguments: [(0, 10), (10, 0), (-1, 10), (Int.max, 2), (Int.max / 2, 2), (8001, 8000)])
    func sizesThatAreEmptyTooLargeOrOverflowHaveNoByteCount(width: Int, height: Int) {
        #expect(ImageFile.decodedByteCount(width: width, height: height) == nil)
    }

    @Test func theByteCountIsFourPerPixelUpToTheLimit() {
        #expect(ImageFile.decodedByteCount(width: 8000, height: 8000) == 256_000_000)
        #expect(ImageFile.decodedByteCount(width: 3, height: 2) == 24)
        // Four bytes per pixel must fit too, whatever limit is asked.
        #expect(ImageFile.decodedByteCount(width: Int.max / 2, height: 1, maximumPixels: .max) == nil)
    }

    // MARK: - More than one frame

    @Test func aFileWithMoreFramesHasNoPixelHash() throws {
        #expect(ImageFile.pixelHash(at: try animation("a.gif", secondSeed: 2)) == nil)
    }

    @Test func filesWithTheSameFirstFrameAreNotIdentical() async throws {
        try animation("a.gif", secondSeed: 2)
        try animation("b.gif", secondSeed: 3)
        // The same file twice is still identical, by its bytes.
        try FileManager.default.copyItem(at: folder.appending(path: "a.gif"), to: folder.appending(path: "a copy.gif"))

        var items: [PhotoItem] = []
        var pairs: [MatchPair] = []
        let engine = ScanEngine(describer: CountingDescriber(), library: FakeLibrary(), cache: nil)
        for await event in engine.events(for: [.folder(folder, id: TestData.source)], control: ScanControl()) {
            switch event {
            case .listed(let found): items = found
            case .pairs(let found): pairs += found
            case .read(_, let found): pairs += found
            }
        }
        // Their first frames look the same, so the scan does pair them: only never as exact.
        let names = Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0.name) })
        let exact = pairs.filter(\.isExact).map { Set([names[$0.first], names[$0.second]]) }
        #expect(exact == [["a.gif", "a copy.gif"]])
        #expect(pairs.contains { !$0.isExact && Set([names[$0.first], names[$0.second]]).contains("b.gif") })
        let identical = Regrouper.groups(items: items, pairs: pairs, level: 0, gap: TimeGap(holdsForScreenshots: false))
        #expect(identical.map { Set($0.members.map { names[$0] }) } == [["a.gif", "a copy.gif"]])
    }

    // MARK: - Reading the whole file

    @Test func theDigestCoversEveryByte() throws {
        let url = folder.appending(path: "big.bin")
        // More than one chunk, and not a multiple of it.
        let data = Data((0..<(3 << 20) + 17).map { UInt8(truncatingIfNeeded: $0 &* 31) })
        try data.write(to: url)
        let digest = try #require(ContentHash.digest(of: url))
        #expect(digest.byteCount == Int64(data.count))
        #expect(digest.hash == Data(SHA256.hash(data: data)))
    }

    @Test func aReadErrorGivesNoHash() {
        // A folder opens and then fails to read: an error, not an empty file.
        #expect(ContentHash.digest(of: folder) == nil)
        #expect(ContentHash.digest(of: folder.appending(path: "missing.jpg")) == nil)
    }

    @Test(arguments: [Int64(99), 101, 0])
    func aFileThatIsNotTheSizeTheScanListedHasNoHash(listed: Int64) throws {
        let url = folder.appending(path: "a.jpg")
        try Data(repeating: 5, count: 100).write(to: url)
        #expect(ContentHash.hash(ofWhole: item(url, bytes: 100)) != nil)
        #expect(ContentHash.hash(ofWhole: item(url, bytes: listed)) == nil)
    }

    @Test func filesThatChangedSizeSinceTheListingAreNotPairedByContent() async throws {
        // Listed at the same size, then one is cut short before it is hashed: no pair.
        let first = folder.appending(path: "a.mov")
        let second = folder.appending(path: "b.mov")
        try Data(repeating: 5, count: 100).write(to: first)
        try Data(repeating: 5, count: 50).write(to: second)
        #expect(ContentHash.hash(ofWhole: item(first, bytes: 100)) != ContentHash.hash(ofWhole: item(second, bytes: 100)))
        #expect(ContentHash.hash(ofWhole: item(second, bytes: 100)) == nil)
    }
}
