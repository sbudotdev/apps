import Foundation
import Testing
@testable import SbuClean

/// Removal on real files in a folder of the test, with a Trash that is another folder of the test.
struct RemoverTests {
    let folder: URL
    let trash: FakeTrash

    init() throws {
        folder = try TestData.folder()
        trash = FakeTrash(folder: try TestData.folder())
    }

    /// Writes a file and returns its item as a scan would have read it.
    private func file(_ name: String, bytes: Int = 100) throws -> PhotoItem {
        let url = folder.appending(path: name)
        try Data(repeating: 7, count: bytes).write(to: url)
        let stamp = try #require(SystemTrash().stamp(of: url))
        var item = PhotoItem(id: url.path(percentEncoded: false), location: .file(url), sourceID: TestData.source, name: name, folder: folder.path(percentEncoded: false))
        item.byteSize = stamp.byteSize
        item.modificationDate = stamp.modified
        return item
    }

    private func libraryItem(_ identifier: String, bytes: Int64 = 500) -> PhotoItem {
        var item = PhotoItem(id: PhotoKitLibrary.idPrefix + identifier, location: .library(identifier), sourceID: TestData.source, name: identifier, folder: "Foto")
        item.byteSize = bytes
        return item
    }

    private func exists(_ item: PhotoItem) -> Bool {
        item.fileURL.map { FileManager.default.fileExists(atPath: $0.path(percentEncoded: false)) } ?? false
    }

    @Test func markedFilesGoToTheTrashAndTheKeeperStays() async throws {
        let keep = try file("keep.jpg")
        let copy = try file("copy.jpg", bytes: 300)
        let group = MatchGroup(kind: .identical, members: [keep.id, copy.id])
        let report = await Remover(files: trash, library: FakeLibrary()).remove([copy.id], groups: [group], items: TestData.dictionary([keep, copy]))

        #expect(report.removed == [copy])
        #expect(report.skipped.isEmpty)
        #expect(report.freedBytes == 300)
        #expect(exists(keep))
        #expect(!exists(copy))
        #expect(trash.trashed == [try #require(copy.fileURL)])
    }

    @Test func aFileChangedSinceTheScanIsSkipped() async throws {
        let keep = try file("keep.jpg")
        let copy = try file("copy.jpg")
        // Edited after the scan: more bytes, so it may no longer be a copy.
        try Data(repeating: 9, count: 250).write(to: try #require(copy.fileURL))
        let group = MatchGroup(kind: .identical, members: [keep.id, copy.id])
        let report = await Remover(files: trash, library: FakeLibrary()).remove([copy.id], groups: [group], items: TestData.dictionary([keep, copy]))

        #expect(report.removed.isEmpty)
        #expect(report.skipped == [SkippedItem(item: copy, reason: .changed)])
        #expect(exists(copy))
        #expect(trash.trashed.isEmpty)
    }

    @Test func aFileTouchedSinceTheScanIsSkippedEvenAtTheSameSize() async throws {
        let keep = try file("keep.jpg")
        let copy = try file("copy.jpg")
        let url = try #require(copy.fileURL)
        try FileManager.default.setAttributes([.modificationDate: Date(timeIntervalSinceNow: 120)], ofItemAtPath: url.path(percentEncoded: false))
        let group = MatchGroup(kind: .identical, members: [keep.id, copy.id])
        let report = await Remover(files: trash, library: FakeLibrary()).remove([copy.id], groups: [group], items: TestData.dictionary([keep, copy]))

        #expect(report.skipped.map(\.reason) == [.changed])
        #expect(exists(copy))
    }

    @Test func aFileGoneSinceTheScanIsSkipped() async throws {
        let keep = try file("keep.jpg")
        let copy = try file("copy.jpg")
        try FileManager.default.removeItem(at: try #require(copy.fileURL))
        let group = MatchGroup(kind: .identical, members: [keep.id, copy.id])
        let report = await Remover(files: trash, library: FakeLibrary()).remove([copy.id], groups: [group], items: TestData.dictionary([keep, copy]))

        #expect(report.removed.isEmpty)
        #expect(report.skipped == [SkippedItem(item: copy, reason: .missing)])
    }

    @Test(arguments: [true, false])
    func nothingIsRemovedWhenThePhotoToKeepIsGoneOrChanged(isGone: Bool) async throws {
        let keep = try file("keep.jpg")
        let first = try file("copy 1.jpg")
        let second = try file("copy 2.jpg")
        let url = try #require(keep.fileURL)
        if isGone {
            try FileManager.default.removeItem(at: url)
        } else {
            try Data(repeating: 1, count: 5).write(to: url)
        }
        let group = MatchGroup(kind: .identical, members: [keep.id, first.id, second.id])
        let report = await Remover(files: trash, library: FakeLibrary()).remove([first.id, second.id], groups: [group], items: TestData.dictionary([keep, first, second]))

        #expect(report.removed.isEmpty)
        #expect(report.skipped.map(\.reason) == [.keeperGone, .keeperGone])
        #expect(exists(first) && exists(second))
        #expect(trash.trashed.isEmpty)
    }

    @Test func aGroupMarkedWholeIsNeverRemoved() async throws {
        let first = try file("a.jpg")
        let second = try file("b.jpg")
        let group = MatchGroup(kind: .identical, members: [first.id, second.id])
        let report = await Remover(files: trash, library: FakeLibrary()).remove([first.id, second.id], groups: [group], items: TestData.dictionary([first, second]))

        #expect(report.removed.isEmpty)
        #expect(report.skipped.map(\.reason) == [.keeperGone, .keeperGone])
        #expect(exists(first) && exists(second))
    }

    @Test func oneUnchangedKeeperIsEnough() async throws {
        let gone = try file("gone.jpg")
        let keep = try file("keep.jpg")
        let copy = try file("copy.jpg")
        try FileManager.default.removeItem(at: try #require(gone.fileURL))
        let group = MatchGroup(kind: .similar, members: [gone.id, keep.id, copy.id])
        let report = await Remover(files: trash, library: FakeLibrary()).remove([copy.id], groups: [group], items: TestData.dictionary([gone, keep, copy]))

        #expect(report.removed == [copy])
    }

    @Test func aVolumeWithoutTrashKeepsItsFiles() async throws {
        let keep = try file("keep.jpg")
        let copy = try file("copy.jpg")
        let noTrash = FakeTrash(folder: trash.folder, hasNoTrash: true)
        let group = MatchGroup(kind: .identical, members: [keep.id, copy.id])
        let report = await Remover(files: noTrash, library: FakeLibrary()).remove([copy.id], groups: [group], items: TestData.dictionary([keep, copy]))

        #expect(report.removed.isEmpty)
        #expect(report.skipped == [SkippedItem(item: copy, reason: .noTrash)])
        #expect(exists(copy))
    }

    @Test func libraryItemsAreDeletedThroughTheLibraryInOneRequest() async throws {
        let items = [libraryItem("keep"), libraryItem("one"), libraryItem("two")]
        let library = FakeLibrary(items: items)
        let group = MatchGroup(kind: .similar, members: items.map(\.id))
        let report = await Remover(files: trash, library: library).remove([items[1].id, items[2].id], groups: [group], items: TestData.dictionary(items))

        #expect(library.deleted == ["one", "two"])
        #expect(report.removed == [items[1], items[2]])
        #expect(report.freedBytes == 1000)
        #expect(trash.trashed.isEmpty)
    }

    @Test func aDeclinedPhotosDialogRemovesNothing() async throws {
        let items = [libraryItem("keep"), libraryItem("one")]
        let library = FakeLibrary(items: items, declinesDeletion: true)
        let group = MatchGroup(kind: .similar, members: items.map(\.id))
        let report = await Remover(files: trash, library: library).remove([items[1].id], groups: [group], items: TestData.dictionary(items))

        #expect(report.removed.isEmpty)
        #expect(report.skipped == [SkippedItem(item: items[1], reason: .declined)])
    }

    @Test func aLibraryItemAlreadyDeletedIsSkippedAndAKeeperInTheLibraryMustExist() async throws {
        let present = [libraryItem("keep"), libraryItem("one")]
        let gone = libraryItem("gone")
        let library = FakeLibrary(items: present)
        let first = MatchGroup(kind: .similar, members: [present[0].id, present[1].id, gone.id])
        let report = await Remover(files: trash, library: library).remove([present[1].id, gone.id], groups: [first], items: TestData.dictionary(present + [gone]))
        #expect(report.removed == [present[1]])
        #expect(report.skipped == [SkippedItem(item: gone, reason: .missing)])

        // The only photo to keep is no longer in the library: its copy on disk stays.
        let copy = try file("copy.jpg")
        let second = MatchGroup(kind: .identical, members: [gone.id, copy.id])
        let other = await Remover(files: trash, library: library).remove([copy.id], groups: [second], items: TestData.dictionary([gone, copy]))
        #expect(other.skipped.map(\.reason) == [.keeperGone])
        #expect(exists(copy))
    }

    @Test func unmarkedGroupsAreNotTouched() async throws {
        let first = try file("a.jpg")
        let second = try file("b.jpg")
        let group = MatchGroup(kind: .identical, members: [first.id, second.id])
        let report = await Remover(files: trash, library: FakeLibrary()).remove([], groups: [group], items: TestData.dictionary([first, second]))
        #expect(report == RemovalReport())
    }
}
