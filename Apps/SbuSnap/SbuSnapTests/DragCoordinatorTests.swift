import CoreGraphics
import Testing
@testable import SbuSnap

struct DragCoordinatorTests {
    final class Clock {
        var time = 0.0
    }

    let mover = FakeWindowMover()
    let preview = FakePreview()
    let clock = Clock()
    let engine: SnapEngine
    let coordinator: DragCoordinator
    var settings = EdgeSettings()

    static let start = CGRect(x: 100, y: 100, width: 800, height: 600)
    static let leftHalf = CGRect(x: 0, y: 25, width: 960, height: 975)

    init() {
        self.init(displays: [EdgeZoneTests.main], settings: EdgeSettings())
    }

    init(displays: [Display], settings: EdgeSettings) {
        let clock = clock
        engine = SnapEngine(mover: mover) { displays }
        coordinator = DragCoordinator(
            engine: engine, displays: { displays }, settings: { settings }, preview: preview, now: { clock.time })
    }

    /// The drag begins in the middle, then the window follows the pointer to `point` and rests there.
    func drag(to point: CGPoint, windowMoves: Bool = true, rest: Double = DragTracker.rest) {
        coordinator.dragged(to: CGPoint(x: 500, y: 110))
        if windowMoves {
            mover.window?.frame.origin = CGPoint(x: point.x - 400, y: point.y)
        }
        coordinator.dragged(to: point)
        clock.time += rest
        coordinator.dragged(to: point)
    }

    @Test func `a window dragged to the left edge shows the left half and takes it when dropped`() {
        drag(to: CGPoint(x: 0, y: 500))
        #expect(preview.frame == Self.leftHalf)
        var placed = 0
        coordinator.onPlaced = { placed += 1 }
        coordinator.dropped()
        #expect(mover.window?.frame == Self.leftHalf)
        #expect(preview.frame == nil)
        #expect(placed == 1)
    }

    @Test func `restore after a drag brings back the frame the window had when the drag began`() {
        drag(to: CGPoint(x: 0, y: 500))
        coordinator.dropped()
        #expect(engine.perform(.restore) == .restored)
        #expect(mover.window?.frame == Self.start)
    }

    @Test func `the preview waits for the pointer to rest`() {
        drag(to: CGPoint(x: 0, y: 500), rest: DragTracker.rest / 2)
        #expect(preview.frame == nil)
        coordinator.dropped()
        #expect(mover.setFrames.isEmpty)
    }

    @Test func `moving away before dropping cancels: the window stays where it is dropped`() {
        drag(to: CGPoint(x: 0, y: 500))
        mover.window?.frame.origin = CGPoint(x: 300, y: 300)
        coordinator.dragged(to: CGPoint(x: 700, y: 300))
        #expect(preview.frame == nil)
        coordinator.dropped()
        #expect(mover.setFrames.isEmpty)
        #expect(mover.window?.frame.origin == CGPoint(x: 300, y: 300))
    }

    @Test func `a drag inside a window, with the window still, proposes nothing`() {
        drag(to: CGPoint(x: 0, y: 500), windowMoves: false)
        #expect(preview.frame == nil)
        coordinator.dropped()
        #expect(mover.setFrames.isEmpty)
    }

    @Test func `resizing a window to the edge proposes nothing`() {
        coordinator.dragged(to: CGPoint(x: 500, y: 110))
        mover.window?.frame = CGRect(x: 0, y: 100, width: 900, height: 600)
        coordinator.dragged(to: CGPoint(x: 0, y: 500))
        clock.time += 1
        coordinator.dragged(to: CGPoint(x: 0, y: 500))
        #expect(preview.frame == nil)
    }

    @Test func `each drag starts clean`() {
        drag(to: CGPoint(x: 0, y: 500))
        coordinator.dropped()
        // The next drag is inside the window: the last one must not count as a window drag.
        drag(to: CGPoint(x: 1919, y: 500), windowMoves: false)
        #expect(preview.frame == nil)
    }

    @Test func `with no window to move nothing is proposed`() {
        mover.window?.isMovable = false
        drag(to: CGPoint(x: 0, y: 500))
        #expect(preview.frame == nil)
    }

    @Test func `switched off, dragging proposes nothing`() {
        var settings = EdgeSettings()
        settings.isOn = false
        let off = DragCoordinatorTests(displays: [EdgeZoneTests.main], settings: settings)
        off.drag(to: CGPoint(x: 0, y: 500))
        #expect(off.preview.frame == nil)
        off.coordinator.dropped()
        #expect(off.mover.setFrames.isEmpty)
    }

    @Test func `on an edge shared by two displays the preview comes after the pause`() {
        let two = DragCoordinatorTests(displays: [EdgeZoneTests.main, EdgeZoneTests.second], settings: EdgeSettings())
        two.drag(to: CGPoint(x: 1919, y: 500))
        #expect(two.preview.frame == nil)
        two.clock.time += EdgeSettings().sharedPause
        two.coordinator.dragged(to: CGPoint(x: 1919, y: 500))
        #expect(two.preview.frame == CGRect(x: 960, y: 25, width: 960, height: 975))
    }

    @Test func `the gap reaches the preview`() {
        engine.gap = 8
        drag(to: CGPoint(x: 900, y: 0))
        #expect(preview.frame == CGRect(x: 8, y: 33, width: 1904, height: 959))
    }
}
