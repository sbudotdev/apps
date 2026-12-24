import Foundation
import Testing
@testable import SbuDisk

struct SunburstLayoutTests {
    /// The children of every drawn folder, and the first ring, fill their parent's arc exactly.
    private func expectArcsFillTheirParents(_ segments: [SunburstSegment], sourceLocation: SourceLocation = #_sourceLocation) {
        var groups: [Int?: [SunburstSegment]] = [:]
        for segment in segments { groups[segment.parent, default: []].append(segment) }
        for (parent, children) in groups {
            let span = parent.map { (segments[$0].start, segments[$0].end) } ?? (0, 1)
            #expect(children.first?.start == span.0, sourceLocation: sourceLocation)
            #expect(children.last?.end == span.1, sourceLocation: sourceLocation)
            for (before, after) in zip(children, children.dropFirst()) {
                #expect(before.end == after.start, sourceLocation: sourceLocation)
            }
            #expect(abs(children.reduce(0) { $0 + ($1.end - $1.start) } - (span.1 - span.0)) < 1e-12, sourceLocation: sourceLocation)
        }
    }

    @Test(arguments: [(1, 0.0), (2, 0.001), (3, 0.01), (5, 0.002), (5, 0.2), (8, 0.0)])
    func arcsAlwaysSumToTheParentsArc(depth: Int, minArc: Double) {
        let segments = SunburstLayout.segments(for: FakeTree.home(), depth: depth, minArc: minArc)
        #expect(!segments.isEmpty)
        #expect(segments.allSatisfy { $0.level <= depth })
        expectArcsFillTheirParents(segments)
    }

    @Test(arguments: [3, 7, 13, 101])
    func arcsSumWithSizesThatDoNotDivideEvenly(count: Int) {
        let tree = FakeTree.Builder().folder("r") { b in
            (1...count).map { index in b.folder("d\(index)") { b in (1...index).map { b.file("f\($0)", Int64($0 * 3 + index)) } } }
        }
        expectArcsFillTheirParents(SunburstLayout.segments(for: tree, depth: 4, minArc: 0))
    }

    @Test func anArcIsAsWideAsItsShare() {
        let tree = FakeTree.Builder().folder("r") { b in [b.file("a", 600), b.file("b", 300), b.file("c", 100)] }
        let segments = SunburstLayout.segments(for: tree, depth: 3, minArc: 0)
        #expect(segments.map(\.name) == ["a", "b", "c"])
        #expect(segments.map(\.start) == [0, 0.6, 0.9])
        #expect(segments.map(\.end) == [0.6, 0.9, 1])
    }

    @Test func smallItemsAreGatheredInOneLastArc() {
        let tree = FakeTree.Builder().folder("r") { b in [b.file("big", 9000)] + (0..<100).map { b.file("s\($0)", 10) } }
        let segments = SunburstLayout.segments(for: tree, depth: 3, minArc: 0.01)
        #expect(segments.count == 2)
        #expect(segments[1].content == .smaller(count: 100))
        #expect(segments[1].size == 1000)
        #expect(segments[1].end == 1)
        expectArcsFillTheirParents(segments)
    }

    @Test func emptyFilesAddNoArc() {
        let tree = FakeTree.Builder().folder("r") { b in [b.file("a", 10), b.file("zero", 0)] }
        let segments = SunburstLayout.segments(for: tree, depth: 3, minArc: 0.001)
        #expect(segments.count == 1)
        #expect(segments[0].end == 1)
    }

    @Test func anEmptyFolderHasNoSegments() {
        let tree = FakeTree.Builder().folder("r") { _ in [] }
        #expect(SunburstLayout.segments(for: tree, depth: 3, minArc: 0).isEmpty)
    }

    @Test func aPackageIsOneArcWithNothingOutside() {
        let tree = FakeTree.Builder().folder("r") { b in [b.folder("App.app", kind: .package) { b in [b.file("x", 10)] }, b.folder("d") { b in [b.file("y", 5)] }] }
        let segments = SunburstLayout.segments(for: tree, depth: 3, minArc: 0)
        #expect(segments.map(\.name) == ["App.app", "d", "y"])
    }

    @Test func whatIsCollectedLeavesTheMapAndTheGapCloses() throws {
        let tree = FakeTree.Builder().folder("r") { b in [b.folder("d") { b in [b.file("big", 800), b.file("small", 100)] }, b.file("f", 100)] }
        var collector = Collector()
        let chain = try #require(tree.chain([0, 1, 2]))
        collector.collect(chain, rootURL: URL(filePath: "/r"))
        let segments = SunburstLayout.segments(for: tree, depth: 3, minArc: 0, collector: collector)
        #expect(segments.map(\.name) == ["d", "small", "f"])
        #expect(segments.map(\.size) == [100, 100, 100])
        #expect(segments[0].end == 0.5)
        expectArcsFillTheirParents(segments)
    }

    @Test func aPointFindsItsSegmentAndThePathToIt() throws {
        let segments = SunburstLayout.segments(for: FakeTree.home(), depth: 4, minArc: 0)
        let index = try #require(SunburstLayout.index(in: segments, level: 3, turn: 0.01))
        #expect(segments[index].name == "Movies")
        let path = SunburstLayout.path(to: index, in: segments)
        #expect(path.count == 3)
        #expect(FakeTree.home().chain([0] + path)?.map(\.name) == ["Macintosh HD", "Users", "giulia", "Movies"])
        #expect(SunburstLayout.index(in: segments, level: 9, turn: 0.5) == nil)
    }

    /// A million items: the layout looks only at what it can draw.
    @Test(.timeLimit(.minutes(1))) func aMillionItemsCostAFewSegments() {
        let tree = FakeTree.wide(folders: 1000, files: 999)
        #expect(tree.itemCount == 1_000_001)
        let clock = ContinuousClock()
        var segments: [SunburstSegment] = []
        let elapsed = clock.measure {
            segments = SunburstLayout.segments(for: tree, depth: 5, minArc: 1.0 / 720)
        }
        // Never more arcs than fit on the rings, however many files there are.
        #expect(segments.count <= 5 * 721)
        expectArcsFillTheirParents(segments)
        // One frame at 60 Hz is 16 ms; a loaded test Mac gets ten times that.
        #expect(elapsed < .milliseconds(160))
    }
}
