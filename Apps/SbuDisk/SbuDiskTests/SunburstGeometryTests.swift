import CoreGraphics
import Testing
@testable import SbuDisk

struct SunburstGeometryTests {
    private let geometry = SunburstGeometry(radius: 100, depth: 4)

    @Test func ringsShareTheRadiusOutsideTheCentre() {
        #expect(geometry.centreRadius == 24)
        #expect(geometry.ring(1).inner == 24)
        #expect(geometry.ring(1).outer == 43)
        #expect(geometry.ring(4).outer == 100)
    }

    @Test(arguments: [(0.0, 0.0, 0), (0.0, -24.0, 0), (0.0, -25.0, 1), (60.0, 0.0, 2), (0.0, 99.0, 4)])
    func aPointFallsOnItsRing(x: Double, y: Double, level: Int) {
        #expect(geometry.level(at: CGSize(width: x, height: y)) == level)
    }

    @Test func outsideTheMapThereIsNothing() {
        #expect(geometry.level(at: CGSize(width: 100, height: 0)) == nil)
        #expect(geometry.level(at: CGSize(width: 80, height: 80)) == nil)
    }

    @Test(arguments: [(0.0, -10.0, 0.0), (10.0, 0.0, 0.25), (0.0, 10.0, 0.5), (-10.0, 0.0, 0.75)])
    func anglesRunClockwiseFromTwelve(x: Double, y: Double, turn: Double) {
        #expect(SunburstGeometry.turn(at: CGSize(width: x, height: y)) == turn)
    }
}
