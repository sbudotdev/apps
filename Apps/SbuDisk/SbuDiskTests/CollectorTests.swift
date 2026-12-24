import Foundation
import Testing
@testable import SbuDisk

struct CollectorTests {
    /// r(0) { d(1) { big(2) 800, small(3) 100 }, f(4) 100 }
    private let tree = FakeTree.Builder().folder("r") { b in
        [b.folder("d") { b in [b.file("big", 800), b.file("small", 100)] }, b.file("f", 100)]
    }
    private let rootURL = URL(filePath: "/Volumes/Test")

    private func collect(_ ids: [UInt32], into collector: inout Collector) throws {
        collector.collect(try #require(tree.chain(ids)), rootURL: rootURL)
    }

    @Test func collectingTakesTheItemOutAndShrinksItsFolders() throws {
        var collector = Collector()
        try collect([0, 1, 2], into: &collector)

        #expect(collector.items.map(\.name) == ["big"])
        #expect(collector.items[0].url.path(percentEncoded: false) == "/Volumes/Test/d/big")
        #expect(collector.items[0].folder == "/Volumes/Test/d/")
        #expect(collector.totalSize == 800)
        #expect(collector.size(of: tree) == 200)
        #expect(collector.size(of: tree.children[0]) == 100)
        #expect(collector.children(of: tree.children[0]).map(\.name) == ["small"])
        // The folder that shrank moves down the list.
        #expect(collector.children(of: tree).map(\.name) == ["d", "f"])
    }

    @Test func puttingBackRestoresEverySize() throws {
        var collector = Collector()
        try collect([0, 1, 2], into: &collector)
        try collect([0, 4], into: &collector)
        collector.putBack(2)
        collector.putBack(4)

        #expect(collector.items.isEmpty)
        #expect(collector.hidden.isEmpty)
        #expect(collector.deductions.isEmpty)
        #expect(collector.size(of: tree) == tree.size)
        #expect(collector.children(of: tree).map(\.name) == ["d", "f"])
    }

    @Test func aFolderAbsorbsItsChildrenAlreadyCollected() throws {
        var collector = Collector()
        try collect([0, 1, 2], into: &collector)
        try collect([0, 1, 3], into: &collector)
        try collect([0, 1], into: &collector)

        #expect(collector.items.map(\.name) == ["d"])
        #expect(collector.totalSize == 900)
        #expect(collector.size(of: tree) == 100)
        collector.putBack(1)
        #expect(collector.size(of: tree) == 1000)
        #expect(collector.size(of: tree.children[0]) == 900)
    }

    @Test func theRootAndWhatIsAlreadyOutCannotBeCollected() throws {
        var collector = Collector()
        try collect([0], into: &collector)
        #expect(collector.items.isEmpty)
        try collect([0, 1], into: &collector)
        try collect([0, 1, 2], into: &collector)
        try collect([0, 1], into: &collector)
        #expect(collector.items.map(\.name) == ["d"])
    }

    @Test func whatWentToTheTrashStaysOutOfTheMap() throws {
        var collector = Collector()
        try collect([0, 1, 2], into: &collector)
        try collect([0, 4], into: &collector)
        collector.markRemoved(2)
        collector.markFailed(4, reason: "In uso")

        #expect(collector.items.map(\.name) == ["f"])
        #expect(collector.items[0].failure == "In uso")
        #expect(collector.totalSize == 100)
        #expect(collector.size(of: tree) == 100)
        // Collecting the folder later counts only what is still there.
        try collect([0, 1], into: &collector)
        #expect(collector.items.last?.size == 100)
    }
}
