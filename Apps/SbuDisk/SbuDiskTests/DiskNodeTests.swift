import Foundation
import Testing
@testable import SbuDisk

struct DiskNodeTests {
    private let tree = FakeTree.Builder().folder("r") { b in [b.folder("d") { b in [b.file("x", 30)] }, b.file("f", 20)] }

    @Test func aChainFollowsTheIds() {
        #expect(tree.chain([0, 1, 2])?.map(\.name) == ["r", "d", "x"])
        #expect(tree.chain([0])?.count == 1)
        #expect(tree.chain([0, 9]) == nil)
        #expect(tree.chain([5]) == nil)
    }

    @Test func hiddenSpaceIsTheDifferenceWithWhatTheVolumeUses() throws {
        let root = tree.addingHiddenSpace(used: 50 + 25_000_000, id: 99, name: "Nascosto")
        #expect(root.size == 50 + 25_000_000)
        let hidden = try #require(root.children.first)
        #expect(hidden.kind == .hiddenSpace)
        #expect(hidden.size == 25_000_000)
        #expect(root.children.map(\.size) == [25_000_000, 30, 20])
        #expect(root.children.reduce(0) { $0 + $1.size } == root.size)
    }

    @Test(arguments: [Int64(0), Int64(50), Int64(50 + 999_999)])
    func noHiddenSpaceWhenTheSizesMatch(used: Int64) {
        let root = tree.addingHiddenSpace(used: used, id: 99, name: "Nascosto")
        #expect(root.children.count == 2)
        #expect(root.size == 50)
    }

    @Test(arguments: ["/System/Volumes/Data", "/.nofollow", "/.resolve", "/.vol"])
    func foldersThatRepeatTheDiskAreLeftOut(path: String) {
        #expect(FTSScanner.isOutsideTheTree(path))
    }

    @Test(arguments: ["/Users", "/System/Volumes", "/Volumes/Data/.vol", "/System/Volumes/Data/Users"])
    func everythingElseIsRead(path: String) {
        #expect(!FTSScanner.isOutsideTheTree(path))
    }
}
