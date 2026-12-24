import Foundation
import Testing
@testable import SbuDisk

@MainActor
final class DiskMapTests {
    private let defaults = TestDefaults()
    private lazy var settings = DiskSettings(defaults: defaults.store)
    private let trasher = FakeTrasher(busy: ["Installer.dmg"], missing: ["Saggio.mp4"])
    private let tree = FakeTree.home()

    private func makeMap(_ tree: DiskNode? = nil, unreadable: Int = 0) -> DiskMap {
        let tree = tree ?? self.tree
        return DiskMap(
            result: ScanResult(root: tree, itemCount: tree.itemCount, unreadableCount: unreadable), rootURL: URL(filePath: "/"), settings: settings,
            policy: CollectPolicy(appPath: "/Applications/Sbu Disk.app", homePath: "/Users/giulia"), trasher: trasher
        )
    }

    private func id(_ names: String..., in map: DiskMap) throws -> [UInt32] {
        var node = map.current
        return try names.map { name in
            node = try #require(node.children.first { $0.name == name })
            return node.id
        }
    }

    @Test func itOpensOnTheRootLargestFirst() {
        let map = makeMap()
        #expect(map.chain.map(\.name) == ["Macintosh HD"])
        #expect(map.items.map(\.name) == ["Users", "Applications", "System", "Library"])
        #expect(map.currentSize == tree.size)
        #expect(abs(map.items.reduce(0) { $0 + map.share(of: $1) } - 1) < 1e-9)
        #expect(!map.segments.isEmpty)
    }

    @Test func enteringGoesDownAndGoingUpSelectsWhereYouWere() throws {
        let map = makeMap()
        map.enter(try id("Users", "giulia", in: map))
        #expect(map.chain.map(\.name) == ["Macintosh HD", "Users", "giulia"])
        #expect(map.selection == nil)
        let home = map.current.id
        map.goUp()
        #expect(map.current.name == "Users")
        #expect(map.selection == home)
        map.goUp()
        map.goUp()
        #expect(map.chain.count == 1)
    }

    @Test func enteringAFileSelectsItInItsFolder() throws {
        let map = makeMap()
        let path = try id("Users", "giulia", "Movies", "Vacanze Sicilia.mov", in: map)
        map.enter(path)
        #expect(map.current.name == "Movies")
        #expect(map.selection == path.last)
    }

    @Test func aPackageCanBeEntered() throws {
        let tree = FakeTree.Builder().folder("r") { b in [b.folder("App.app", kind: .package) { b in [b.file("bin", 10)] }] }
        let map = makeMap(tree)
        map.enter([1])
        #expect(map.current.name == "App.app")
        #expect(map.items.map(\.name) == ["bin"])
    }

    @Test func theBreadcrumbGoesBackToAnyLevel() throws {
        let map = makeMap()
        map.enter(try id("Users", "giulia", "Movies", in: map))
        map.go(toLevel: 1)
        #expect(map.chain.map(\.name) == ["Macintosh HD", "Users"])
        #expect(map.items.first { $0.id == map.selection }?.name == "giulia")
        map.go(toLevel: 5)
        #expect(map.chain.count == 2)
    }

    @Test func collectingClosesTheGapAndMovesTheSelectionOn() throws {
        let map = makeMap()
        map.enter(try id("Users", "giulia", "Movies", in: map))
        let before = map.currentSize
        let first = try #require(map.items.first)
        map.selection = first.id
        map.collectSelection()

        #expect(map.collector.items.map(\.name) == ["Matrimonio Sara 4K.mov"])
        #expect(map.collector.items[0].url.path(percentEncoded: false) == "/Users/giulia/Movies/Matrimonio Sara 4K.mov")
        #expect(map.currentSize == before - first.size)
        #expect(!map.items.contains { $0.id == first.id })
        #expect(map.selection == map.items.first?.id)
        #expect(abs(map.segments.filter { $0.level == 1 }.reduce(0) { $0 + ($1.end - $1.start) } - 1) < 1e-12)

        map.putBack(first.id)
        #expect(map.currentSize == before)
        #expect(map.items.first?.id == first.id)
    }

    @Test func systemFoldersAndHiddenSpaceCannotBeCollected() throws {
        let map = makeMap(tree.addingHiddenSpace(used: tree.size + 5_000_000_000, id: 9000, name: "Nascosto"))
        #expect(!map.canCollect(try id("System", in: map)))
        #expect(!map.canCollect(try id("Users", in: map)))
        #expect(!map.canCollect(try id("Users", "giulia", "Documents", in: map)))
        #expect(!map.canCollect([9000]))
        #expect(map.canCollect(try id("Users", "giulia", "Documents", "Tesi.pages", in: map)))
        map.collect(try id("System", in: map))
        #expect(map.collector.items.isEmpty)
    }

    @Test func hiddenFilesLeaveTheListWhenTheSettingIsOff() throws {
        let map = makeMap()
        map.enter(try id("Users", "giulia", "Documents", in: map))
        #expect(map.items.map(\.name).contains(".bozze"))
        settings.showsHidden = false
        map.refresh()
        #expect(!map.items.map(\.name).contains(".bozze"))
        // The map still counts them.
        #expect(map.segments.contains { $0.name == ".bozze" })
    }

    @Test func theNoticeShowsWhereSomethingCouldNotBeRead() throws {
        let map = makeMap(unreadable: 1)
        #expect(map.showsAccessNotice)
        map.enter(try id("Users", "giulia", "Movies", in: map))
        #expect(!map.showsAccessNotice)
        map.goUp()
        map.enter(try id("Library", in: map))
        #expect(map.showsAccessNotice)
        #expect(!makeMap().showsAccessNotice)
    }

    @Test func theTrashTakesWhatItCanAndSaysWhyNotTheRest() async throws {
        let map = makeMap()
        map.enter(try id("Users", "giulia", in: map))
        map.collect(try id("Movies", "Vacanze Sicilia.mov", in: map))
        map.collect(try id("Movies", "Montaggi", "Saggio.mp4", in: map))
        map.collect(try id("Downloads", "Installer.dmg", in: map))
        let report = await map.moveToTrash()

        #expect(report == TrashReport(movedCount: 1, movedSize: 21_000_000_000, missingCount: 1, failedCount: 1))
        #expect(trasher.trashed.map { $0.path(percentEncoded: false) } == ["/Users/giulia/Movies/Vacanze Sicilia.mov"])
        #expect(map.collector.items.map(\.name) == ["Installer.dmg"])
        #expect(map.collector.items[0].failure?.isEmpty == false)
        // What went and what was gone stay out of the map; what failed can be put back.
        #expect(map.currentSize == tree.children[0].size - 21_000_000_000 - 4_000_000_000 - 8_000_000_000)
        map.putBack(map.collector.items[0].id)
        #expect(map.currentSize == tree.children[0].size - 25_000_000_000)
    }

    @Test func previewAndFinderUseTheRealPath() throws {
        let map = makeMap()
        map.enter(try id("Users", "giulia", "Pictures", in: map))
        map.selection = map.items.first?.id
        map.previewSelection()
        #expect(map.previewURL?.path(percentEncoded: false) == "/Users/giulia/Pictures/Libreria Foto.photoslibrary")
    }

    /// A million items: moving around and collecting never walk the whole tree.
    @Test(.timeLimit(.minutes(1))) func aMillionItemsStayQuick() throws {
        let map = makeMap(FakeTree.wide(folders: 1000, files: 999))
        let clock = ContinuousClock()
        let elapsed = try clock.measure {
            let folder = try #require(map.items.first)
            map.enter([folder.id])
            let file = try #require(map.items.first)
            map.collect([file.id])
            map.goUp()
            map.collect([try #require(map.items.last).id])
            map.putBack(file.id)
        }
        #expect(map.collector.items.count == 1)
        #expect(elapsed < .milliseconds(250))
    }
}
