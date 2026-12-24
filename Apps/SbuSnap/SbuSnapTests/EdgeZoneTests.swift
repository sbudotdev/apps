import CoreGraphics
import Testing
@testable import SbuSnap

struct EdgeZoneTests {
    static let main = Display(
        frame: CGRect(x: 0, y: 0, width: 1920, height: 1080), visibleFrame: CGRect(x: 0, y: 25, width: 1920, height: 975))
    /// To the right of `main`, same height.
    static let second = Display(
        frame: CGRect(x: 1920, y: 0, width: 1920, height: 1080), visibleFrame: CGRect(x: 1920, y: 25, width: 1920, height: 1055))
    static let ultraWide = Display(
        frame: CGRect(x: 0, y: 0, width: 3440, height: 1440), visibleFrame: CGRect(x: 0, y: 25, width: 3440, height: 1415))

    @Test(arguments: [
        (CGPoint(x: 0, y: 500), SnapCommand.leftHalf),
        (CGPoint(x: 1919, y: 500), .rightHalf),
        (CGPoint(x: 900, y: 0), .maximize),
        (CGPoint(x: 0, y: 0), .topLeft),
        (CGPoint(x: 2, y: 90), .topLeft),
        (CGPoint(x: 90, y: 2), .topLeft),
        (CGPoint(x: 1919, y: 3), .topRight),
        (CGPoint(x: 1, y: 1079), .bottomLeft),
        (CGPoint(x: 1919, y: 1079), .bottomRight),
        (CGPoint(x: 300, y: 1079), .leftThird),
        (CGPoint(x: 960, y: 1079), .centerThird),
        (CGPoint(x: 1700, y: 1079), .rightThird),
    ])
    func `each edge proposes its command`(point: CGPoint, command: SnapCommand) {
        #expect(EdgeZone.zone(for: point, in: [Self.main])?.command == command)
    }

    @Test(arguments: [CGPoint(x: 960, y: 540), CGPoint(x: 7, y: 500), CGPoint(x: 900, y: 1073), CGPoint(x: -50, y: 500)])
    func `away from the edges nothing is proposed`(point: CGPoint) {
        #expect(EdgeZone.zone(for: point, in: [Self.main]) == nil)
    }

    @Test(arguments: [
        (0, 960.0, SnapCommand.leftTwoThirds), (1, 300.0, .leftTwoThirds),
        (1, 1700.0, .rightTwoThirds), (2, 960.0, .rightTwoThirds),
        (0, 1700.0, .maximize), (1, 960.0, .centerThird), (0, 300.0, .leftThird),
    ])
    func `sliding along the bottom edge widens the proposal`(start: Int, x: Double, command: SnapCommand) {
        let zone = EdgeZone.zone(for: CGPoint(x: x, y: 1079), in: [Self.main], bottomStart: start)
        #expect(zone?.command == command)
    }

    @Test(arguments: zip(
        [100.0, 700, 1300, 1900, 2500, 3300],
        [SnapCommand.topLeftSixth, .bottomLeftSixth, .topCenterSixth, .bottomCenterSixth, .topRightSixth, .bottomRightSixth]))
    func `on an ultra-wide display the bottom edge proposes sixths`(x: Double, command: SnapCommand) {
        #expect(EdgeZone.zone(for: CGPoint(x: x, y: 1439), in: [Self.ultraWide])?.command == command)
    }

    @Test func `an edge between two displays is shared, the outer ones are not`() {
        let displays = [Self.main, Self.second]
        #expect(EdgeZone.zone(for: CGPoint(x: 1919, y: 500), in: displays)
            == EdgeZone(command: .rightHalf, display: 0, isShared: true))
        #expect(EdgeZone.zone(for: CGPoint(x: 1921, y: 500), in: displays)
            == EdgeZone(command: .leftHalf, display: 1, isShared: true))
        #expect(EdgeZone.zone(for: CGPoint(x: 0, y: 500), in: displays)?.isShared == false)
        #expect(EdgeZone.zone(for: CGPoint(x: 3839, y: 500), in: displays)?.isShared == false)
        #expect(EdgeZone.zone(for: CGPoint(x: 2500, y: 0), in: displays)?.isShared == false)
    }

    @Test func `an edge is shared only where the other display really touches it`() {
        // A shorter display beside the main one, aligned to its top.
        let short = Display(
            frame: CGRect(x: 1920, y: 0, width: 1280, height: 720), visibleFrame: CGRect(x: 1920, y: 0, width: 1280, height: 720))
        #expect(EdgeZone.zone(for: CGPoint(x: 1919, y: 400), in: [Self.main, short])?.isShared == true)
        #expect(EdgeZone.zone(for: CGPoint(x: 1919, y: 900), in: [Self.main, short])?.isShared == false)
    }

    @Test func `a display above shares the top edge`() {
        let above = Display(
            frame: CGRect(x: 0, y: -1080, width: 1920, height: 1080), visibleFrame: CGRect(x: 0, y: -1080, width: 1920, height: 1080))
        #expect(EdgeZone.zone(for: CGPoint(x: 900, y: 0), in: [Self.main, above])
            == EdgeZone(command: .maximize, display: 0, isShared: true))
        #expect(EdgeZone.zone(for: CGPoint(x: 900, y: -1), in: [Self.main, above])?.display == 1)
    }

    @Test func `switched off, no edge proposes anything`() {
        var settings = EdgeSettings()
        settings.isOn = false
        #expect(EdgeZone.zone(for: CGPoint(x: 0, y: 500), in: [Self.main], settings: settings) == nil)
    }

    @Test(arguments: [
        (\EdgeSettings.left, CGPoint(x: 0, y: 500)), (\.right, CGPoint(x: 1919, y: 500)),
        (\.top, CGPoint(x: 900, y: 0)), (\.bottom, CGPoint(x: 900, y: 1079)), (\.corners, CGPoint(x: 0, y: 0)),
    ] as [(WritableKeyPath<EdgeSettings, Bool> & Sendable, CGPoint)])
    func `each edge can be switched off alone`(edge: WritableKeyPath<EdgeSettings, Bool> & Sendable, point: CGPoint) {
        var settings = EdgeSettings()
        #expect(EdgeZone.zone(for: point, in: [Self.main], settings: settings) != nil)
        settings[keyPath: edge] = false
        let zone = EdgeZone.zone(for: point, in: [Self.main], settings: settings)
        // With the corners off, a corner falls back to the edge it is on.
        #expect(edge == \.corners ? zone?.command == .leftHalf : zone == nil)
    }
}
