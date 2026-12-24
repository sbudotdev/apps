import Foundation
import Testing
@testable import SbuClean

struct ScanEngineTests {
    let photos: PhotoFolder
    let describer = CountingDescriber()

    init() throws {
        photos = try PhotoFolder()
    }

    private func scan(_ engine: ScanEngine) async -> (items: [PhotoItem], pairs: [MatchPair]) {
        var items: [String: PhotoItem] = [:]
        var pairs: [MatchPair] = []
        for await event in engine.events(for: [.folder(photos.url, id: TestData.source)], control: ScanControl()) {
            switch event {
            case .listed(let found): items = TestData.dictionary(found)
            case .pairs(let found): pairs += found
            case .read(let item, let found):
                items[item.id] = item
                pairs += found
            }
        }
        return (Array(items.values), pairs)
    }

    private func groups(_ result: (items: [PhotoItem], pairs: [MatchPair]), level: Double) -> [Set<String>: MatchKind] {
        let groups = Regrouper.groups(items: result.items, pairs: result.pairs, level: level, gap: TimeGap(holdsForScreenshots: false))
        return Dictionary(uniqueKeysWithValues: groups.map { (Set($0.members), $0.kind) })
    }

    @Test func findsIdenticalFilesIdenticalPixelsAndIdenticalVideos() async {
        let result = await scan(ScanEngine(describer: describer, library: FakeLibrary(), cache: nil))
        #expect(groups(result, level: 0) == [
            photos.ids("p1.png", "p1 (1).png", "p1-meta.png"): .identical,
            photos.ids("v1.mov", "v2.mov"): .identical,
        ])
    }

    @Test func findsTheSmallerCopyAsSimilarAndLeavesOtherPicturesAlone() async {
        let result = await scan(ScanEngine(describer: describer, library: FakeLibrary(), cache: nil))
        #expect(groups(result, level: 1) == [
            photos.ids("p1.png", "p1 (1).png", "p1-meta.png", "p1-small.jpg"): .similar,
            photos.ids("v1.mov", "v2.mov"): .identical,
        ])
    }

    @Test func fillsTheDetailsOfEveryImage() async throws {
        let result = await scan(ScanEngine(describer: describer, library: FakeLibrary(), cache: nil))
        let small = try #require(result.items.first { $0.name == "p1-small.jpg" })
        #expect(small.pixelWidth == 160 && small.pixelHeight == 120)
        #expect(small.sharpness > 0)
        #expect(!small.isScreenshot)
        // A PNG no camera wrote is a screenshot.
        #expect(result.items.first { $0.name == "p2.png" }?.isScreenshot == true)
        let video = try #require(result.items.first { $0.name == "v3.mov" })
        #expect(video.kind == .video && video.pixelCount == 0)
        // Six images described once each; videos never.
        #expect(describer.count == 6)
    }

    @Test func videosCanBeLeftOut() async {
        let result = await scan(ScanEngine(describer: describer, library: FakeLibrary(), cache: nil, formats: Formats(includesVideos: false)))
        #expect(!result.items.contains { $0.kind == .video })
    }

    @Test func aSecondScanReadsTheDescriptorsFromTheCache() async throws {
        let cache = AnalysisStore(directory: try TestData.folder())
        let first = await scan(ScanEngine(describer: describer, library: FakeLibrary(), cache: cache))
        #expect(describer.count == 6)
        let second = await scan(ScanEngine(describer: describer, library: FakeLibrary(), cache: cache))
        #expect(describer.count == 6)
        #expect(groups(first, level: 1) == groups(second, level: 1))

        // A file that changed is described again.
        try TestData.write(TestData.picture(seed: 9), to: photos.file("p2.png"))
        _ = await scan(ScanEngine(describer: describer, library: FakeLibrary(), cache: cache))
        #expect(describer.count == 7)
    }

    @Test func oneWorkerFindsTheSameAsMany() async {
        let single = await scan(ScanEngine(describer: describer, library: FakeLibrary(), cache: nil, workers: 1))
        let many = await scan(ScanEngine(describer: describer, library: FakeLibrary(), cache: nil, workers: 8))
        #expect(groups(single, level: 1) == groups(many, level: 1))
    }

    @Test func leavingTheLoopStopsTheScan() async {
        let engine = ScanEngine(describer: describer, library: FakeLibrary(), cache: nil, workers: 1)
        for await event in engine.events(for: [.folder(photos.url, id: TestData.source)], control: ScanControl()) {
            if case .read = event { break }
        }
        // One worker, stopped after the first image: the others were never described.
        try? await Task.sleep(for: .milliseconds(200))
        #expect(describer.count < 6)
    }

    @Test func aPausedScanWaitsAndGoesOn() async {
        let control = ScanControl()
        await control.setPaused(true)
        let engine = ScanEngine(describer: describer, library: FakeLibrary(), cache: nil)
        let events = engine.events(for: [.folder(photos.url, id: TestData.source)], control: control)
        try? await Task.sleep(for: .milliseconds(200))
        #expect(describer.count == 0)
        await control.setPaused(false)
        var read = 0
        for await event in events {
            if case .read = event { read += 1 }
        }
        #expect(read == 9)
    }

    @Test func libraryItemsAreComparedByThePictureTheMacHas() async throws {
        let picture = TestData.picture(seed: 1)
        func item(_ identifier: String, bytes: Int64, kind: ItemKind = .image) -> PhotoItem {
            var item = PhotoItem(id: PhotoKitLibrary.idPrefix + identifier, location: .library(identifier), sourceID: TestData.source, name: identifier, folder: "Foto")
            item.byteSize = bytes
            item.pixelWidth = 320
            item.pixelHeight = 240
            item.captureDate = Date(timeIntervalSinceReferenceDate: 0)
            item.kind = kind
            return item
        }
        let library = FakeLibrary(
            items: [item("same-1", bytes: 500), item("same-2", bytes: 500), item("edited", bytes: 700), item("other", bytes: 500), item("clip-1", bytes: 9000, kind: .video), item("clip-2", bytes: 9000, kind: .video)],
            pictures: ["same-1": picture, "same-2": picture, "edited": picture, "other": TestData.picture(seed: 5)]
        )
        var items: [PhotoItem] = []
        var pairs: [MatchPair] = []
        for await event in ScanEngine(describer: describer, library: library, cache: nil).events(for: [.library(id: TestData.source)], control: ScanControl()) {
            switch event {
            case .listed(let found): items = found
            case .pairs(let found): pairs += found
            case .read(_, let found): pairs += found
            }
        }
        let prefix = PhotoKitLibrary.idPrefix
        let identical = Regrouper.groups(items: items, pairs: pairs, level: 0, gap: TimeGap()).map { Set($0.members) }
        #expect(Set(identical) == [[prefix + "same-1", prefix + "same-2"], [prefix + "clip-1", prefix + "clip-2"]])
        let similar = Regrouper.groups(items: items, pairs: pairs, level: 1, gap: TimeGap()).map { Set($0.members) }
        #expect(similar.contains([prefix + "same-1", prefix + "same-2", prefix + "edited"]))
    }
}
