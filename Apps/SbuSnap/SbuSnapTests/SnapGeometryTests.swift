import CoreGraphics
import Testing
@testable import SbuSnap

struct SnapGeometryTests {
    static let main = Display(
        frame: CGRect(x: 0, y: 0, width: 1920, height: 1080), visibleFrame: CGRect(x: 0, y: 25, width: 1920, height: 975))
    /// A vertical display on the right, its top above the main one's.
    static let vertical = Display(
        frame: CGRect(x: 1920, y: -400, width: 1080, height: 1920),
        visibleFrame: CGRect(x: 1920, y: -375, width: 1080, height: 1895))
    static let both = [main, vertical]

    @Test(arguments: [
        (CGRect(x: 100, y: 100, width: 800, height: 600), 0),
        (CGRect(x: 2000, y: 0, width: 800, height: 600), 1),
        (CGRect(x: 1800, y: 100, width: 800, height: 600), 1),
        (CGRect(x: 1400, y: 100, width: 800, height: 600), 0),
        (CGRect(x: 9000, y: 9000, width: 800, height: 600), 0),
    ])
    func `a window belongs to the display that holds most of it`(window: CGRect, expected: Int) {
        #expect(SnapGeometry.displayIndex(for: window, in: Self.both) == expected)
    }

    @Test func `no display, no target`() {
        #expect(SnapGeometry.target(for: .leftHalf, window: .zero, displays: []) == nil)
    }

    @Test func `a command uses the visible area of the window's display`() {
        let window = CGRect(x: 2000, y: 0, width: 800, height: 600)
        #expect(SnapGeometry.target(for: .leftHalf, window: window, displays: Self.both)
            == CGRect(x: 1920, y: -375, width: 540, height: 1895))
    }

    @Test(arguments: [
        (CGRect(x: 100, y: 100, width: 800, height: 600), CGRect(x: 560, y: 213, width: 800, height: 600)),
        (CGRect(x: 0, y: 25, width: 801, height: 601), CGRect(x: 560, y: 212, width: 801, height: 601)),
        // Larger than the visible area: it is cut to fit.
        (CGRect(x: 0, y: 0, width: 3000, height: 2000), CGRect(x: 0, y: 25, width: 1920, height: 975)),
    ])
    func `centre keeps the size and stays on whole points`(window: CGRect, expected: CGRect) {
        #expect(SnapGeometry.target(for: .center, window: window, displays: [Self.main]) == expected)
    }

    @Test(arguments: [SnapCommand.nextDisplay, .previousDisplay])
    func `with one display the display commands do nothing`(command: SnapCommand) {
        let window = CGRect(x: 0, y: 25, width: 960, height: 975)
        #expect(SnapGeometry.target(for: command, window: window, displays: [Self.main]) == nil)
    }

    @Test(arguments: [SnapCommand.leftHalf, .rightHalf, .topHalf, .bottomRight, .maximize])
    func `a window keeps its position on the next display`(command: SnapCommand) throws {
        let onMain = try #require(command.frame(in: Self.main.visibleFrame))
        let onVertical = try #require(command.frame(in: Self.vertical.visibleFrame))
        #expect(SnapGeometry.target(for: .nextDisplay, window: onMain, displays: Self.both) == onVertical)
        #expect(SnapGeometry.target(for: .previousDisplay, window: onVertical, displays: Self.both) == onMain)
    }

    @Test func `next wraps round and previous goes the other way`() throws {
        let third = Display(
            frame: CGRect(x: -1920, y: 0, width: 1920, height: 1080),
            visibleFrame: CGRect(x: -1920, y: 25, width: 1920, height: 1055))
        let displays = [Self.main, Self.vertical, third]
        let window = try #require(SnapCommand.maximize.frame(in: third.visibleFrame))
        #expect(SnapGeometry.target(for: .nextDisplay, window: window, displays: displays) == Self.main.visibleFrame)
        #expect(SnapGeometry.target(for: .previousDisplay, window: window, displays: displays) == Self.vertical.visibleFrame)
    }

    @Test func `restore has no target of its own`() {
        #expect(SnapGeometry.target(for: .restore, window: .zero, displays: Self.both) == nil)
    }
}
