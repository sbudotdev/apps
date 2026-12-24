import CoreGraphics
import Testing
@testable import SbuSnap

struct SnapEngineTests {
    let mover = FakeWindowMover()
    let engine: SnapEngine
    static let original = CGRect(x: 100, y: 100, width: 800, height: 600)
    static let leftHalf = CGRect(x: 0, y: 25, width: 960, height: 975)

    init() {
        engine = SnapEngine(mover: mover) { SnapGeometryTests.both }
    }

    @Test func `a command places the window in front`() {
        #expect(engine.perform(.leftHalf) == .placed)
        #expect(mover.window?.frame == Self.leftHalf)
    }

    @Test func `the same command twice changes nothing the second time`() {
        #expect(engine.perform(.leftHalf) == .placed)
        #expect(engine.perform(.leftHalf) == .unchanged)
        #expect(mover.setFrames.count == 1)
    }

    @Test func `restore brings back the frame before the first command, once`() {
        _ = engine.perform(.leftHalf)
        _ = engine.perform(.topRight)
        #expect(engine.perform(.restore) == .restored)
        #expect(mover.window?.frame == Self.original)
        #expect(engine.perform(.restore) == .unchanged)
    }

    @Test func `restore on a window never placed does nothing`() {
        #expect(engine.perform(.restore) == .unchanged)
        #expect(mover.setFrames.isEmpty)
    }

    @Test func `each window has its own frame to restore`() {
        _ = engine.perform(.leftHalf)
        let second = CGRect(x: 300, y: 300, width: 500, height: 400)
        mover.window = SnapWindow(id: 2, frame: second)
        _ = engine.perform(.rightHalf)
        #expect(engine.perform(.restore) == .restored)
        #expect(mover.window?.frame == second)
    }

    @Test func `without the permission nothing moves`() {
        mover.isTrusted = false
        #expect(engine.perform(.leftHalf) == .noPermission)
        #expect(engine.movableFrontWindow() == nil)
        #expect(mover.setFrames.isEmpty)
    }

    @Test func `with no window in front the command says so`() {
        mover.window = nil
        #expect(engine.perform(.leftHalf) == .noWindow)
    }

    @Test func `full-screen windows, sheets and windows without a title bar are left alone`() {
        mover.window?.isMovable = false
        #expect(engine.perform(.leftHalf) == .ignored)
        #expect(mover.setFrames.isEmpty)
    }

    @Test func `an ignored app is left alone, the others are not`() {
        engine.ignoredApps = ["dev.example.editor"]
        #expect(engine.perform(.leftHalf) == .ignored)
        #expect(engine.movableFrontWindow() == nil)
        mover.window?.appID = "dev.example.other"
        #expect(engine.perform(.leftHalf) == .placed)
    }

    @Test func `a window that cannot shrink goes to the frame's origin and keeps its size`() {
        mover.minimumSize = CGSize(width: 1200, height: 700)
        #expect(engine.perform(.topRight) == .placed)
        #expect(mover.window?.frame == CGRect(x: 960, y: 25, width: 1200, height: 700))
    }

    @Test func `the gap reaches the frame`() {
        engine.gap = 8
        _ = engine.perform(.maximize)
        #expect(mover.window?.frame == CGRect(x: 8, y: 33, width: 1904, height: 959))
    }

    @Test func `next display moves a left half to the other display's left half`() {
        _ = engine.perform(.leftHalf)
        #expect(engine.perform(.nextDisplay) == .placed)
        #expect(mover.window?.frame == CGRect(x: 1920, y: -375, width: 540, height: 1895))
    }

    @Test func `a frame chosen by dragging restores to where the drag began`() throws {
        let window = try #require(mover.window)
        // The window has already followed the pointer when it is dropped.
        mover.window?.frame = CGRect(x: 1500, y: 40, width: 800, height: 600)
        #expect(engine.place(window, at: Self.leftHalf, from: Self.original) == .placed)
        #expect(engine.perform(.restore) == .restored)
        #expect(mover.window?.frame == Self.original)
    }
}
