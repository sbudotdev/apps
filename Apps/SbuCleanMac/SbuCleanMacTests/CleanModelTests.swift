import Foundation
import Testing
@testable import SbuClean

@MainActor
struct CleanModelTests {
    let photos: PhotoFolder
    let describer = CountingDescriber()
    let trash: FakeTrash
    let store: StateStore

    init() throws {
        photos = try PhotoFolder()
        trash = FakeTrash(folder: try TestData.folder())
        store = StateStore(directory: try TestData.folder())
    }

    private func model(library: FakeLibrary = FakeLibrary()) -> CleanModel {
        CleanModel(library: library, describer: describer, trash: trash, bookmarks: FakeBookmarks(), store: store, cache: nil)
    }

    private func scanned() async -> CleanModel {
        let model = model()
        model.addFolder(photos.url)
        model.level = 1
        await model.scan()
        return model
    }

    // MARK: - Sources

    @Test func startsEmptyAndCannotScan() {
        let model = model()
        #expect(model.sources.isEmpty && !model.canScan && model.phase == .idle)
        #expect(model.freeableBytes == 0)
    }

    @Test func aFolderIsAddedOnceAndAFileIsNot() {
        let model = model()
        model.addFolder(photos.url)
        model.addFolder(photos.url)
        model.addFolder(photos.file("p1.png"))
        #expect(model.sources.count == 1)
        #expect(model.sources[0].kind == .folder && model.sources[0].name == photos.url.lastPathComponent)
        #expect(model.canScan)
    }

    @Test func sourcesAndSettingsSurviveARelaunch() {
        let first = model()
        first.addFolder(photos.url)
        first.level = 0.2
        first.gap.isOn = true
        first.apply(.originals)
        first.setLocked(true, "/somewhere/a.jpg")

        let second = model()
        #expect(second.sources == first.sources)
        #expect(second.level == 0.2 && second.gap.isOn)
        #expect(second.rules == RulePreset.originals.rules)
        #expect(second.isLocked("/somewhere/a.jpg"))
        #expect(second.canScan && second.missingSources.isEmpty)
    }

    @Test func aFolderThatIsGoneIsNotFoundAndCanBeChosenAgainOrRemoved() throws {
        let gone = try TestData.folder()
        let first = model()
        first.addFolder(gone)
        try FileManager.default.removeItem(at: gone)

        let second = model()
        let id = try #require(second.sources.first?.id)
        #expect(second.missingSources == [id])
        #expect(!second.canScan)

        second.relocate(id, to: photos.url)
        #expect(second.missingSources.isEmpty && second.canScan)
        #expect(second.sources[0].path == photos.url.path(percentEncoded: false))

        second.removeSource(id)
        #expect(second.sources.isEmpty)
        #expect(model().sources.isEmpty)
    }

    @Test func thePhotosLibraryAsksOnlyWhenAdded() async {
        let model = model(library: FakeLibrary(access: .notAsked))
        #expect(model.libraryAccess == .notAsked)
        await model.addLibrary()
        await model.addLibrary()
        #expect(model.libraryAccess == .allowed)
        #expect(model.sources.map(\.kind) == [.photosLibrary])
    }

    @Test func aDeniedLibraryIsNotAdded() async {
        let model = model(library: FakeLibrary(access: .denied))
        await model.addLibrary()
        #expect(model.sources.isEmpty && model.libraryAccess == .denied)
    }

    // MARK: - Scan, groups, marks

    @Test func aScanFindsTheGroupsAndMarksThemByTheRules() async {
        let model = await scanned()
        #expect(model.phase == .done)
        #expect(model.totalCount == 9 && model.readCount == 9)
        #expect(model.counts[model.sources[0].id] == 9)
        #expect(model.groups.map(\.kind) == [.identical, .similar])
        let similar = model.groups(of: .similar)[0]
        #expect(Set(similar.members) == photos.ids("p1.png", "p1 (1).png", "p1-meta.png", "p1-small.jpg"))
        // One photo per group stays; the small copy and the "(1)" go.
        #expect(model.marked.count == 4)
        #expect(model.marked.isSuperset(of: photos.ids("p1-small.jpg", "p1 (1).png")))
        #expect(model.freeableBytes == model.markedItems.reduce(0) { $0 + $1.byteSize })
        #expect(model.freeableBytes > 0)
    }

    @Test func movingTheLevelRegroupsWithoutComparingAgain() async {
        let model = await scanned()
        let described = describer.count
        let read = model.readCount
        #expect(model.groups(of: .similar).count == 1)

        model.level = 0
        #expect(model.groups(of: .similar).isEmpty)
        #expect(Set(model.groups.map { Set($0.members) }) == [photos.ids("p1.png", "p1 (1).png", "p1-meta.png"), photos.ids("v1.mov", "v2.mov")])
        #expect(!model.marked.contains(photos.id("p1-small.jpg")))

        model.level = 1
        #expect(model.groups(of: .similar).count == 1)
        model.gap.isOn = true
        #expect(describer.count == described && model.readCount == read)
    }

    @Test func changingTheRulesRemarksAtOnceWithoutScanning() async {
        let model = await scanned()
        let described = describer.count
        model.rules = [RuleSetting(rule: .cleanName)]
        #expect(model.marked.contains(photos.id("p1 (1).png")))
        // Smallest first is not a rule; switching every rule off keeps the first of each group.
        model.rules = RulePreset.best.rules.map { RuleSetting(rule: $0.rule, isOn: false) }
        #expect(model.marked.count == 4)
        model.rules = [RuleSetting(rule: .highestResolution)]
        #expect(model.marked.contains(photos.id("p1-small.jpg")))
        #expect(describer.count == described)
    }

    @Test func theLastPhotoOfAGroupCannotBeMarked() async throws {
        let model = await scanned()
        let group = try #require(model.groups(of: .similar).first)
        let keeper = try #require(group.members.first { !model.marked.contains($0) })
        #expect(!model.setMarked(true, keeper))
        #expect(model.refusal == .lastOfGroup)
        #expect(!model.marked.contains(keeper))

        // Free another one, and the keeper can go.
        let other = try #require(group.members.first { $0 != keeper })
        #expect(model.toggleMark(other))
        #expect(model.refusal == nil)
        #expect(model.setMarked(true, keeper))
        #expect(model.marked.intersection(group.members).count == group.members.count - 1)
    }

    @Test func aLockedPhotoIsNeverMarked() async {
        let model = await scanned()
        let small = photos.id("p1-small.jpg")
        model.setLocked(true, small)
        #expect(!model.marked.contains(small))
        #expect(!model.setMarked(true, small))
        #expect(model.refusal == .locked)
        // The locked photo stays and the other three go.
        #expect(model.marked.isSuperset(of: photos.ids("p1.png", "p1 (1).png", "p1-meta.png")))
    }

    @Test func clearAndAutoMark() async {
        let model = await scanned()
        model.clearMarks()
        #expect(model.marked.isEmpty && model.freeableBytes == 0)
        model.markAutomatically()
        #expect(model.marked.count == 4)
    }

    @Test func cancellingKeepsTheModelUsable() async {
        let model = model()
        model.addFolder(photos.url)
        model.startScan()
        model.pauseScan()
        model.cancelScan()
        for _ in 0..<200 where model.phase != .done {
            try? await Task.sleep(for: .milliseconds(20))
        }
        #expect(model.phase == .done)
        #expect(model.readCount <= model.totalCount)
        // Every group found so far is a real one.
        #expect(model.groups.allSatisfy { $0.members.count > 1 })
        await model.scan()
        #expect(model.readCount == 9)
    }

    // MARK: - Removal

    @Test func removalMovesTheMarkedFilesAndShowsTheSpaceFreed() async {
        let model = await scanned()
        let marked = model.marked
        let bytes = model.freeableBytes
        await model.removeMarked()

        #expect(Set(trash.trashed.map { $0.lastPathComponent }) == Set(marked.map { ($0 as NSString).lastPathComponent }))
        #expect(model.lastReport?.removed.count == 4)
        #expect(model.freedBytes == bytes)
        #expect(model.showsFreed && model.isClosing)
        #expect(model.groups.isEmpty && model.marked.isEmpty)
        // One of each group is still on disk.
        #expect(FileManager.default.fileExists(atPath: photos.file("p1.png").path) || FileManager.default.fileExists(atPath: photos.file("p1-meta.png").path))
    }

    @Test func aFileChangedOrGoneBeforeTheRemovalIsSkippedAndListed() async throws {
        let model = await scanned()
        #expect(model.marked.isSuperset(of: photos.ids("p1-small.jpg", "p1 (1).png")))
        try Data(repeating: 3, count: 10).write(to: photos.file("p1-small.jpg"))
        try FileManager.default.removeItem(at: photos.file("p1 (1).png"))
        await model.removeMarked()

        let report = try #require(model.lastReport)
        let reasons = Dictionary(uniqueKeysWithValues: report.skipped.map { ($0.item.name, $0.reason) })
        #expect(reasons == ["p1-small.jpg": .changed, "p1 (1).png": .missing])
        #expect(report.removed.count == 2)
        #expect(FileManager.default.fileExists(atPath: photos.file("p1-small.jpg").path))
        // The changed file is still in the results; the one that is gone is not.
        #expect(model.items[photos.id("p1-small.jpg")] != nil)
        #expect(!model.items.keys.contains { $0.hasSuffix("p1 (1).png") })
    }

    @Test func removingNothingDoesNothing() async {
        let model = await scanned()
        model.clearMarks()
        await model.removeMarked()
        #expect(model.lastReport == nil && !model.isClosing && trash.trashed.isEmpty)
    }

    @Test func removingASourceDropsWhatWasFoundInIt() async throws {
        let model = await scanned()
        model.removeSource(try #require(model.sources.first?.id))
        #expect(model.items.isEmpty && model.groups.isEmpty && model.marked.isEmpty)
    }
}
