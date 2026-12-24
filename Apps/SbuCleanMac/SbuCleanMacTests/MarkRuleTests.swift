import Foundation
import Testing
@testable import SbuClean

struct MarkRuleTests {
    /// Seven photos, each the only winner of one rule. All but `cleanName` are named like copies,
    /// so that rule has one winner too.
    static let winners: [MarkRule: PhotoItem] = [
        .highestResolution: photo("resolution", name: "a (1).jpg", width: 4000, height: 3000),
        .largestFile: photo("size", name: "b (1).jpg", bytes: 9000),
        .rawOverJPEG: photo("raw", name: "c (1).dng", raw: true),
        .oldest: photo("oldest", name: "d (1).jpg", date: Date(timeIntervalSinceReferenceDate: -5000)),
        .cleanName: photo("name", name: "e.jpg"),
        .favoriteOrEdited: photo("favorite", name: "f (1).jpg", favorite: true),
        .sharpest: photo("sharp", name: "g (1).jpg", sharpness: 500),
    ]
    static let group = MarkRule.allCases.compactMap { winners[$0] }

    @Test(arguments: MarkRule.allCases)
    func oneWinner(rule: MarkRule) throws {
        let winner = try #require(Self.winners[rule])
        #expect(rule.winners(among: Self.group) == [winner])
        #expect(rule.winners(among: Self.group.reversed()) == [winner])
    }

    @Test(arguments: MarkRule.allCases)
    func tieKeepsEveryone(rule: MarkRule) {
        let tied = [photo("a"), photo("b"), photo("c")]
        #expect(rule.winners(among: tied) == tied)
    }

    @Test func editedCountsAsFavorite() {
        let edited = photo("edited", edited: true)
        #expect(MarkRule.favoriteOrEdited.winners(among: [photo("plain"), edited, photo("favorite", favorite: true)]).map(\.id) == ["edited", "favorite"])
    }

    @Test func aPhotoWithoutDateIsNeverTheOldest() {
        let dated = photo("dated", date: Date(timeIntervalSinceReferenceDate: 100))
        #expect(MarkRule.oldest.winners(among: [photo("undated", date: nil), dated]) == [dated])
    }

    @Test func onlyAClearDifferenceInSharpnessCounts() {
        let items = [photo("a", sharpness: 100), photo("b", sharpness: 110), photo("c", sharpness: 60)]
        #expect(MarkRule.sharpest.winners(among: items).map(\.id) == ["a", "b"])
    }

    @Test func sharpnessNotMeasuredIsATie() {
        let videos = [photo("a", sharpness: 0), photo("b", sharpness: 0)]
        #expect(MarkRule.sharpest.winners(among: videos) == videos)
    }
}
