import CoreGraphics
import Testing
@testable import SbuSnap

/// `#require` cannot call a mutating method on a struct: the box makes the call non-mutating.
final class TrackerBox {
    private var tracker = DragTracker()

    func update(point: CGPoint, time: Double, displays: [Display], settings: EdgeSettings) -> (zone: EdgeZone, wait: Double)? {
        tracker.update(point: point, time: time, displays: displays, settings: settings)
    }
}

struct DragTrackerTests {
    let settings = EdgeSettings()
    static let one = [EdgeZoneTests.main]
    static let two = [EdgeZoneTests.main, EdgeZoneTests.second]

    @Test func `away from the edges there is nothing to show`() {
        let tracker = TrackerBox()
        #expect(tracker.update(point: CGPoint(x: 900, y: 500), time: 0, displays: Self.one, settings: settings) == nil)
    }

    @Test func `the preview waits for the pointer to rest on the edge`() throws {
        let tracker = TrackerBox()
        let edge = CGPoint(x: 0, y: 500)
        let arriving = try #require(tracker.update(point: edge, time: 0, displays: Self.one, settings: settings))
        #expect(arriving.zone.command == .leftHalf)
        #expect(arriving.wait == DragTracker.rest)
        let resting = try #require(tracker.update(point: edge, time: DragTracker.rest, displays: Self.one, settings: settings))
        #expect(resting.wait == 0)
    }

    @Test func `a shared edge waits for the pause, so the window can cross`() throws {
        let tracker = TrackerBox()
        let edge = CGPoint(x: 1919, y: 500)
        let arriving = try #require(tracker.update(point: edge, time: 0, displays: Self.two, settings: settings))
        #expect(arriving.wait == settings.sharedPause)
        let soon = try #require(tracker.update(point: edge, time: 0.2, displays: Self.two, settings: settings))
        #expect(soon.wait > 0)
        let later = try #require(tracker.update(point: edge, time: 0.5, displays: Self.two, settings: settings))
        #expect(later.wait == 0)
    }

    @Test func `crossing to the other display starts the pause again`() throws {
        let tracker = TrackerBox()
        _ = tracker.update(point: CGPoint(x: 1919, y: 500), time: 0, displays: Self.two, settings: settings)
        let crossed = try #require(tracker.update(point: CGPoint(x: 1921, y: 500), time: 0.45, displays: Self.two, settings: settings))
        #expect(crossed.zone.display == 1)
        #expect(crossed.wait == settings.sharedPause)
    }

    @Test func `leaving the edge and coming back starts the rest again`() throws {
        let tracker = TrackerBox()
        let edge = CGPoint(x: 0, y: 500)
        _ = tracker.update(point: edge, time: 0, displays: Self.one, settings: settings)
        #expect(tracker.update(point: CGPoint(x: 400, y: 500), time: 1, displays: Self.one, settings: settings) == nil)
        let back = try #require(tracker.update(point: edge, time: 2, displays: Self.one, settings: settings))
        #expect(back.wait == DragTracker.rest)
    }

    @Test func `sliding along the bottom edge goes from a third to two thirds, then back`() throws {
        let tracker = TrackerBox()
        func command(x: CGFloat, time: Double) throws -> SnapCommand {
            try #require(tracker.update(point: CGPoint(x: x, y: 1079), time: time, displays: Self.one, settings: settings)).zone.command
        }
        #expect(try command(x: 300, time: 0) == .leftThird)
        #expect(try command(x: 960, time: 1) == .leftTwoThirds)
        #expect(try command(x: 1700, time: 2) == .maximize)
        #expect(try command(x: 300, time: 3) == .leftThird)
    }

    @Test func `leaving the bottom edge forgets where the slide began`() throws {
        let tracker = TrackerBox()
        _ = tracker.update(point: CGPoint(x: 300, y: 1079), time: 0, displays: Self.one, settings: settings)
        _ = tracker.update(point: CGPoint(x: 960, y: 900), time: 1, displays: Self.one, settings: settings)
        let again = try #require(tracker.update(point: CGPoint(x: 960, y: 1079), time: 2, displays: Self.one, settings: settings))
        #expect(again.zone.command == .centerThird)
    }
}
