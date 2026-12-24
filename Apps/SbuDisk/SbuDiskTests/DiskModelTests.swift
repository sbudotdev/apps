import Foundation
import Testing
@testable import SbuDisk

@MainActor
final class DiskModelTests {
    private let defaults = TestDefaults()
    private let volumes = FakeVolumes()
    private let trasher = FakeTrasher()

    private func makeModel(scanner: FakeScanner = FakeScanner(), access: FakeFolderAccess = FakeFolderAccess()) -> DiskModel {
        DiskModel(
            scanner: scanner, trasher: trasher, volumeListing: volumes, access: access,
            settings: DiskSettings(defaults: defaults.store),
            policy: CollectPolicy(appPath: "/Applications/Sbu Disk.app", homePath: "/Users/giulia")
        )
    }

    /// Waits for the model to get somewhere, without sleeping a fixed time.
    private func wait(_ condition: () -> Bool) async throws {
        let deadline = ContinuousClock.now + .seconds(10)
        while !condition() {
            try #require(ContinuousClock.now < deadline, "timed out")
            try await Task.sleep(for: .milliseconds(5))
        }
    }

    @Test func volumesAreListedWithTheStartupDiskFirst() {
        let model = makeModel()
        #expect(model.volumes.map(\.name) == ["Macintosh HD", "Archivio", "NAS di casa"])
        #expect(model.startupVolume?.name == "Macintosh HD")
    }

    @Test func aMountAndAnEjectShowAtTheNextRefresh() {
        let model = makeModel()
        volumes.list = [FakeVolumes.startup]
        model.refreshVolumes()
        #expect(model.volumes.count == 1)
        volumes.list = FakeVolumes.sample
        model.refreshVolumes()
        #expect(model.volumes.count == 3)
    }

    @Test func aVolumeScanOpensItsMapWithTheHiddenSpace() async throws {
        let model = makeModel()
        model.analyze(FakeVolumes.startup.url)
        try await wait { model.map != nil }

        let map = try #require(model.map)
        #expect(model.scans[FakeVolumes.startup.url] == .done)
        #expect(map.current.name == "Macintosh HD")
        #expect(map.currentSize == FakeVolumes.startup.used)
        let hidden = try #require(map.items.first { $0.kind == .hiddenSpace })
        #expect(hidden.size == FakeVolumes.startup.used - FakeTree.home().size)
        #expect(map.showsAccessNotice)
    }

    @Test func aFolderScanGetsItsRowAndNoHiddenSpace() async throws {
        let model = makeModel()
        model.analyzeFolder()
        try await wait { model.map != nil }

        #expect(model.folders.map { $0.path(percentEncoded: false) } == ["/Users/giulia/Movies"])
        #expect(model.map?.items.contains { $0.kind == .hiddenSpace } == false)
    }

    @Test func pickingAnotherFolderInThePanelMapsThatFolder() async throws {
        let model = makeModel(access: FakeFolderAccess(picksAnotherFolder: true))
        model.analyze(FakeVolumes.startup.url)
        try await wait { model.map != nil }

        #expect(model.scans[FakeVolumes.startup.url] == nil)
        #expect(model.folders.map { $0.path(percentEncoded: false) } == ["/Users/giulia/Movies"])
        #expect(model.map?.items.contains { $0.kind == .hiddenSpace } == false)
    }

    @Test func sayingNoInThePanelStartsNothing() async throws {
        let model = makeModel(access: FakeFolderAccess(allows: false))
        model.analyze(FakeVolumes.startup.url)
        model.analyzeFolder()
        try await Task.sleep(for: .milliseconds(50))
        #expect(model.scans.isEmpty)
        #expect(model.folders.isEmpty)
        #expect(model.map == nil)
    }

    @Test func twoVolumesScanAtTheSameTimeAndOneCanBeCancelled() async throws {
        let model = makeModel(scanner: FakeScanner(hangs: true))
        model.analyze(FakeVolumes.startup.url)
        model.analyze(FakeVolumes.external.url)
        try await wait { model.scans.count == 2 && model.scans.values.allSatisfy { $0 != .scanning(ScanProgress()) } }

        // The window is free while they run: this very test is on the main actor.
        guard case .scanning(let progress) = model.scans[FakeVolumes.external.url] else {
            Issue.record("not scanning")
            return
        }
        #expect(progress.items > 0)
        model.cancel(FakeVolumes.startup.url)
        #expect(model.scans[FakeVolumes.startup.url] == nil)
        #expect(model.scans[FakeVolumes.external.url] != nil)
        model.cancel(FakeVolumes.external.url)
        #expect(model.map == nil)
    }

    @Test func anEjectedVolumeStopsItsScanAndTheAppGoesOn() async throws {
        let model = makeModel(scanner: FakeScanner(error: .unreachable))
        model.analyze(FakeVolumes.external.url)
        try await wait { model.scans[FakeVolumes.external.url] == .stopped }
        #expect(model.map == nil)
    }

    @Test func aSecondMapWaitsInItsRowWhileYouLookAtTheFirst() async throws {
        let model = makeModel()
        model.analyze(FakeVolumes.startup.url)
        try await wait { model.map != nil }
        let first = model.map
        model.analyze(FakeVolumes.external.url)
        try await wait { model.scans[FakeVolumes.external.url] == .done }
        #expect(model.map === first)
        model.openMap(for: FakeVolumes.external.url)
        #expect(model.map?.current.name == "Archivio")
    }

    @Test func analysingAgainReplacesTheMapOnScreen() async throws {
        let model = makeModel()
        model.analyze(FakeVolumes.startup.url)
        try await wait { model.map != nil }
        let first = model.map
        model.analyzeAgain()
        try await wait { model.map !== first && model.map != nil }
        #expect(model.map?.current.name == "Macintosh HD")
    }

    @Test func movingToTheTrashEndsOnTheOpeningScreenWithTheClosure() async throws {
        let model = makeModel()
        model.analyze(FakeVolumes.startup.url)
        try await wait { model.map != nil }
        let map = try #require(model.map)
        let applications = try #require(map.items.first { $0.name == "Applications" })
        map.collect([applications.id, applications.children[1].id])
        await model.moveToTrash()

        #expect(trasher.trashed.map { $0.path(percentEncoded: false) } == ["/Applications/Giochi.app"])
        #expect(model.movedToTrash == 9_000_000_000)
        #expect(model.map == nil)
        #expect(model.showsClosure)
    }

    @Test func aFailedMoveStaysOnTheMapWithNoClosure() async throws {
        let model = DiskModel(
            scanner: FakeScanner(), trasher: FakeTrasher(busy: ["Giochi.app"]), volumeListing: volumes, access: FakeFolderAccess(),
            settings: DiskSettings(defaults: defaults.store),
            policy: CollectPolicy(appPath: "/Applications/Sbu Disk.app", homePath: "/Users/giulia")
        )
        model.analyze(FakeVolumes.startup.url)
        try await wait { model.map != nil }
        let map = try #require(model.map)
        let applications = try #require(map.items.first { $0.name == "Applications" })
        map.collect([applications.id, applications.children[1].id])
        await model.moveToTrash()

        #expect(model.map === map)
        #expect(!model.showsClosure)
        #expect(model.movedToTrash == 0)
        #expect(model.lastReport?.failedCount == 1)
    }

    @Test func settingsSurviveARelaunch() {
        let defaults = defaults.store
        let settings = DiskSettings(defaults: defaults)
        #expect(settings.showsHidden)
        #expect(settings.units == .decimal)
        settings.showsHidden = false
        settings.units = .binary
        let again = DiskSettings(defaults: defaults)
        #expect(!again.showsHidden)
        #expect(again.units == .binary)
    }

    @Test(arguments: [("/Volumes/X/", "/Volumes/X"), ("/Volumes/X", "/Volumes/X"), ("/", "/"), ("/Users/a/../a/Movies/", "/Users/a/Movies")])
    func aFolderHasOneBookmarkKey(path: String, key: String) {
        #expect(SandboxFolderAccess.key(for: URL(filePath: path)) == key)
    }

    @Test func theCartiglioCarriesTheDate() {
        let date = Date(timeIntervalSince1970: 1_798_142_400) // 24 Dec 2026
        #expect(DisksView.cartiglio(on: date, locale: Locale(identifier: "it_IT")).hasPrefix("Sbu · Disk · gio 24 dic"))
        #expect(DisksView.cartiglio(on: date, locale: Locale(identifier: "en_US")).hasPrefix("Sbu · Disk · Thu, Dec 24"))
    }

    @Test(arguments: ["sbudisk:12", "sbudisk:12/40/7"])
    func aDraggedItemCarriesItsPath(payload: String) throws {
        let path = try #require(CollectorStrip.path(from: payload))
        #expect(CollectorStrip.payload(for: path) == payload)
    }

    @Test(arguments: ["", "12", "sbudisk:", "sbudisk:abc", "file:///x"])
    func anythingElseDroppedOnTheCollectorIsIgnored(payload: String) {
        #expect(CollectorStrip.path(from: payload) == nil)
    }
}
