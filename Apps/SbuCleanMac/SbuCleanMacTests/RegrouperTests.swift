import Foundation
import Testing
@testable import SbuClean

struct RegrouperTests {
    static func at(_ seconds: TimeInterval) -> Date {
        Date(timeIntervalSinceReferenceDate: seconds)
    }

    let items = [photo("a", date: at(0)), photo("b", date: at(10)), photo("c", date: at(500)), photo("d", date: at(9000)), photo("e", date: at(9001))]
    let pairs = [
        MatchPair(first: "a", second: "b", distance: 0, isExact: true),
        MatchPair(first: "b", second: "c", distance: 0.05, isExact: false),
        MatchPair(first: "d", second: "e", distance: 0.2, isExact: false),
    ]

    @Test func atLevelZeroOnlyExactPairsJoin() {
        let groups = Regrouper.groups(items: items, pairs: pairs, level: 0, gap: TimeGap())
        #expect(groups == [MatchGroup(kind: .identical, members: ["a", "b"])])
    }

    @Test(arguments: [(0.1, 1), (0.2, 2), (0.5, 2), (0.79, 2), (0.8, 3), (1.0, 3)])
    func theLevelSetsHowFarPairsJoin(level: Double, memberCountOfFirstGroupOrGroups: Int) {
        let groups = Regrouper.groups(items: items, pairs: pairs, level: level, gap: TimeGap())
        switch memberCountOfFirstGroupOrGroups {
        case 1: #expect(groups == [MatchGroup(kind: .identical, members: ["a", "b"])])
        case 2: #expect(groups == [MatchGroup(kind: .similar, members: ["a", "b", "c"])])
        default: #expect(groups == [MatchGroup(kind: .similar, members: ["a", "b", "c"]), MatchGroup(kind: .similar, members: ["d", "e"])])
        }
    }

    @Test func aGroupJoinedOnlyByExactPairsIsIdentical() {
        let exact = [MatchPair(first: "a", second: "b", distance: 0, isExact: true), MatchPair(first: "b", second: "c", distance: 0, isExact: true)]
        #expect(Regrouper.groups(items: items, pairs: exact, level: 1, gap: TimeGap()) == [MatchGroup(kind: .identical, members: ["a", "b", "c"])])
    }

    @Test func identicalGroupsComeFirst() {
        let pairs = [MatchPair(first: "a", second: "b", distance: 0.1, isExact: false), MatchPair(first: "d", second: "e", distance: 0, isExact: true)]
        #expect(Regrouper.groups(items: items, pairs: pairs, level: 1, gap: TimeGap()).map(\.kind) == [.identical, .similar])
    }

    @Test func theTimeGapKeepsApartPhotosTakenFarInTime() {
        var gap = TimeGap()
        gap.isOn = true
        gap.seconds = 60
        // b and c are 490 s apart: the similar pair no longer joins. The exact pair always does.
        let groups = Regrouper.groups(items: items, pairs: pairs, level: 1, gap: gap)
        #expect(groups == [MatchGroup(kind: .identical, members: ["a", "b"]), MatchGroup(kind: .similar, members: ["d", "e"])])
    }

    @Test func aPhotoWithoutDateNeverJoinsUnderATimeGap() {
        let items = [photo("a", date: nil), photo("b", date: Self.at(0))]
        let pairs = [MatchPair(first: "a", second: "b", distance: 0.1, isExact: false)]
        var gap = TimeGap()
        gap.isOn = true
        #expect(Regrouper.groups(items: items, pairs: pairs, level: 1, gap: gap).isEmpty)
        #expect(Regrouper.groups(items: items, pairs: pairs, level: 1, gap: TimeGap()).count == 1)
    }

    @Test func screenshotsKeepTheTimeGapEvenWhenItIsOff() {
        let items = [photo("a", date: Self.at(0), screenshot: true), photo("b", date: Self.at(3600), screenshot: true), photo("c", date: Self.at(3610), screenshot: true)]
        let pairs = [MatchPair(first: "a", second: "b", distance: 0.1, isExact: false), MatchPair(first: "b", second: "c", distance: 0.1, isExact: false)]
        #expect(Regrouper.groups(items: items, pairs: pairs, level: 1, gap: TimeGap()) == [MatchGroup(kind: .similar, members: ["b", "c"])])

        var loose = TimeGap()
        loose.holdsForScreenshots = false
        #expect(Regrouper.groups(items: items, pairs: pairs, level: 1, gap: loose) == [MatchGroup(kind: .similar, members: ["a", "b", "c"])])
    }

    @Test func anItemIsInOneGroupAtMostAndPairsOfUnknownItemsAreIgnored() {
        let pairs = pairs + [MatchPair(first: "c", second: "d", distance: 0.01, isExact: false), MatchPair(first: "a", second: "gone", distance: 0, isExact: true)]
        let groups = Regrouper.groups(items: items, pairs: pairs, level: 1, gap: TimeGap())
        #expect(groups == [MatchGroup(kind: .similar, members: ["a", "b", "c", "d", "e"])])
    }

    @Test(arguments: [(-1.0, Float(0)), (0, 0), (0.5, 0.125), (1, 0.25), (3, 0.25)])
    func theLevelIsClamped(level: Double, distance: Float) {
        #expect(Regrouper.distance(atLevel: level) == distance)
    }
}
