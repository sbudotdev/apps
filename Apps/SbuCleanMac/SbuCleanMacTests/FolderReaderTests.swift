import Foundation
import Testing
import UniformTypeIdentifiers
@testable import SbuClean

struct FolderReaderTests {
    let folder: URL

    init() throws {
        folder = try TestData.folder()
        let picture = TestData.picture(seed: 1, width: 40, height: 30)
        try FileManager.default.createDirectory(at: folder.appending(path: "sub/deeper"), withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: folder.appending(path: "Libreria.photoslibrary/originals"), withIntermediateDirectories: true)
        try TestData.write(picture, to: folder.appending(path: "a.png"))
        try TestData.write(picture, to: folder.appending(path: "sub/deeper/b.jpg"), type: .jpeg)
        try TestData.write(picture, to: folder.appending(path: ".hidden.png"))
        try TestData.write(picture, to: folder.appending(path: "Libreria.photoslibrary/originals/inside.png"))
        try Data(repeating: 0, count: 64).write(to: folder.appending(path: "clip.mov"))
        try Data(repeating: 0, count: 64).write(to: folder.appending(path: "shot.dng"))
        try Data("ciao".utf8).write(to: folder.appending(path: "notes.txt"))
    }

    private func names(_ formats: Formats) -> [String] {
        FolderReader.items(in: folder, sourceID: TestData.source, formats: formats).map(\.name).sorted()
    }

    @Test func readsSubfoldersAndSkipsHiddenFilesAndPackages() {
        #expect(names(Formats()) == ["a.png", "b.jpg", "clip.mov", "shot.dng"])
    }

    @Test func formatsLeaveOutVideosAndRAW() {
        #expect(names(Formats(includesRAW: false, includesVideos: true)) == ["a.png", "b.jpg", "clip.mov"])
        #expect(names(Formats(includesRAW: true, includesVideos: false)) == ["a.png", "b.jpg", "shot.dng"])
    }

    @Test func everyFileAddsTheRest() {
        #expect(names(Formats(includesRAW: true, includesVideos: false, includesEveryFile: true)) == ["a.png", "b.jpg", "clip.mov", "notes.txt", "shot.dng"])
    }

    @Test func anItemCarriesWhatTheFileSays() throws {
        let items = FolderReader.items(in: folder, sourceID: TestData.source, formats: Formats())
        let raw = try #require(items.first { $0.name == "shot.dng" })
        #expect(raw.isRAW && raw.kind == .image && raw.byteSize == 64)
        let video = try #require(items.first { $0.name == "clip.mov" })
        #expect(video.kind == .video)
        let nested = try #require(items.first { $0.name == "b.jpg" })
        #expect(nested.folder.hasSuffix("sub/deeper/") || nested.folder.hasSuffix("sub/deeper"))
        #expect(nested.modificationDate != nil && nested.captureDate != nil)
        #expect(nested.fileURL != nil && nested.sourceID == TestData.source)
    }
}
