import Testing
@testable import SbuBinder

struct SessionLogTests {
    private let ariel = CopyKey(game: "lorcana", cardID: "1", language: "it", finish: "normal")
    private let arielFoil = CopyKey(game: "lorcana", cardID: "1", language: "it", finish: "foil")
    private let stitch = CopyKey(game: "lorcana", cardID: "2", language: "en", finish: "normal")

    @Test func rowsCountEachCopyLatestFirst() {
        var log = SessionLog()
        log.add(ariel)
        log.add(stitch)
        log.add(ariel)
        #expect(log.count == 3)
        #expect(log.latest == ariel)
        #expect(log.rows == [.init(copy: ariel, quantity: 2), .init(copy: stitch, quantity: 1)])
    }

    @Test func removingOneTakesTheMostRecentSaveOfThatCopy() {
        var log = SessionLog()
        log.add(ariel)
        log.add(stitch)
        let removed = log.removeOne(ariel)
        #expect(removed)
        #expect(log.rows == [.init(copy: stitch, quantity: 1)])
        let removedAgain = log.removeOne(ariel)
        #expect(!removedAgain)
        #expect(log.count == 1)
    }

    @Test func undoWalksBackThroughTheSession() {
        var log = SessionLog()
        log.add(ariel)
        log.add(stitch)
        if let latest = log.latest { log.removeOne(latest) }
        #expect(log.latest == ariel)
    }

    @Test func theLatestSaveCanChangeFinish() {
        var log = SessionLog()
        log.add(stitch)
        log.add(ariel)
        log.replaceLatest(with: arielFoil)
        #expect(log.latest == arielFoil)
        #expect(log.rows == [.init(copy: arielFoil, quantity: 1), .init(copy: stitch, quantity: 1)])
    }
}
