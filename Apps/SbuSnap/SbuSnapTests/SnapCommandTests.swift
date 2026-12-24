import CoreGraphics
import Testing
@testable import SbuSnap

struct SnapCommandTests {
    /// Visible areas: landscape with menu bar and Dock, vertical, ultra-wide, and one with odd sizes.
    nonisolated static let areas = [
        CGRect(x: 0, y: 25, width: 1920, height: 975),
        CGRect(x: 1920, y: 25, width: 1080, height: 1895),
        CGRect(x: -3440, y: 25, width: 3440, height: 1415),
        CGRect(x: 0, y: 33, width: 1511, height: 949),
    ]

    @Test(arguments: [
        (SnapCommand.leftHalf, CGRect(x: 0, y: 25, width: 960, height: 975)),
        (.rightHalf, CGRect(x: 960, y: 25, width: 960, height: 975)),
        (.topHalf, CGRect(x: 0, y: 25, width: 1920, height: 488)),
        (.bottomHalf, CGRect(x: 0, y: 513, width: 1920, height: 487)),
        (.topRight, CGRect(x: 960, y: 25, width: 960, height: 488)),
        (.bottomLeft, CGRect(x: 0, y: 513, width: 960, height: 487)),
        (.leftThird, CGRect(x: 0, y: 25, width: 640, height: 975)),
        (.centerThird, CGRect(x: 640, y: 25, width: 640, height: 975)),
        (.rightThird, CGRect(x: 1280, y: 25, width: 640, height: 975)),
        (.leftTwoThirds, CGRect(x: 0, y: 25, width: 1280, height: 975)),
        (.centerTwoThirds, CGRect(x: 320, y: 25, width: 1280, height: 975)),
        (.rightTwoThirds, CGRect(x: 640, y: 25, width: 1280, height: 975)),
        (.topCenterSixth, CGRect(x: 640, y: 25, width: 640, height: 488)),
        (.bottomRightSixth, CGRect(x: 1280, y: 513, width: 640, height: 487)),
        (.maximize, CGRect(x: 0, y: 25, width: 1920, height: 975)),
    ])
    func `frame on a landscape display`(command: SnapCommand, expected: CGRect) {
        #expect(command.frame(in: Self.areas[0]) == expected)
    }

    @Test(arguments: [
        (SnapCommand.leftHalf, CGRect(x: 1920, y: 25, width: 540, height: 1895)),
        (.leftThird, CGRect(x: 1920, y: 25, width: 1080, height: 632)),
        (.centerThird, CGRect(x: 1920, y: 657, width: 1080, height: 631)),
        (.rightThird, CGRect(x: 1920, y: 1288, width: 1080, height: 632)),
        (.rightTwoThirds, CGRect(x: 1920, y: 657, width: 1080, height: 1263)),
        (.topRightSixth, CGRect(x: 1920, y: 1288, width: 540, height: 632)),
        (.bottomLeftSixth, CGRect(x: 2460, y: 25, width: 540, height: 632)),
    ])
    func `on a vertical display thirds and sixths are rows`(command: SnapCommand, expected: CGRect) {
        #expect(command.frame(in: Self.areas[1]) == expected)
    }

    @Test(arguments: [SnapCommand.center, .restore, .nextDisplay, .previousDisplay])
    func `commands that depend on the window have no frame of their own`(command: SnapCommand) {
        #expect(command.frame(in: Self.areas[0]) == nil)
    }

    @Test(arguments: areas)
    func `every frame is on whole points inside the visible area`(area: CGRect) throws {
        for command in SnapCommand.allCases {
            guard let frame = command.frame(in: area) else { continue }
            #expect(frame == frame.integral, "\(command)")
            #expect(area.contains(frame), "\(command)")
            #expect(frame.width > 0 && frame.height > 0, "\(command)")
        }
    }

    /// Groups of commands that must cover the visible area with no overlap and no line left over.
    nonisolated static let tilings: [[SnapCommand]] = [
        [.leftHalf, .rightHalf], [.topHalf, .bottomHalf],
        [.topLeft, .topRight, .bottomLeft, .bottomRight],
        [.leftThird, .centerThird, .rightThird],
        [.leftTwoThirds, .rightThird], [.leftThird, .rightTwoThirds],
        [.topLeftSixth, .topCenterSixth, .topRightSixth, .bottomLeftSixth, .bottomCenterSixth, .bottomRightSixth],
    ]

    @Test(arguments: areas, tilings)
    func `neighbours tile the visible area exactly`(area: CGRect, commands: [SnapCommand]) throws {
        let frames = try commands.map { try #require($0.frame(in: area)) }
        #expect(frames.reduce(0) { $0 + $1.width * $1.height } == area.width * area.height)
        #expect(frames.reduce(CGRect.null) { $0.union($1) } == area)
        for (index, frame) in frames.enumerated() {
            for other in frames[(index + 1)...] {
                #expect(frame.intersection(other).isEmpty)
            }
        }
    }

    @Test(arguments: [CGFloat(4), 5, 8, 16])
    func `the gap is whole at the screen edges and between two windows`(gap: CGFloat) throws {
        let area = Self.areas[0]
        let left = try #require(SnapCommand.leftHalf.frame(in: area, gap: gap))
        let right = try #require(SnapCommand.rightHalf.frame(in: area, gap: gap))
        #expect(left.minX - area.minX == gap)
        #expect(left.minY - area.minY == gap)
        #expect(area.maxY - left.maxY == gap)
        #expect(area.maxX - right.maxX == gap)
        #expect(right.minX - left.maxX == gap)
        #expect(left == left.integral && right == right.integral)
    }

    @Test func `every command with a frame has a different one`() {
        let frames = SnapCommand.allCases.compactMap { $0.frame(in: Self.areas[2]) }
        #expect(Set(frames.map { "\($0)" }).count == frames.count)
    }
}
