import Foundation

extension DiskModel {
    /// The app on fakes: three volumes, a home folder that looks real, a Trash that touches nothing.
    static func preview(scanner: FakeScanner = FakeScanner(), settings: DiskSettings = DiskSettings()) -> DiskModel {
        DiskModel(
            scanner: scanner, trasher: FakeTrasher(), volumeListing: FakeVolumes(), access: FakeFolderAccess(), settings: settings,
            policy: CollectPolicy(appPath: "/Applications/Sbu Disk.app", homePath: "/Users/giulia")
        )
    }
}

extension DiskMap {
    /// A map of the fake home, in the user's folder; `collected` puts two items aside.
    static func preview(collected: Bool = false, settings: DiskSettings = DiskSettings()) -> DiskMap {
        let tree = FakeTree.home().addingHiddenSpace(used: 311_600_000_000, id: 9000, name: String(localized: "Spazio che non posso leggere"))
        let map = DiskMap(
            result: ScanResult(root: tree, itemCount: tree.itemCount, unreadableCount: 1), rootURL: URL(filePath: "/"), settings: settings,
            policy: CollectPolicy(appPath: "/Applications/Sbu Disk.app", homePath: "/Users/giulia"), trasher: FakeTrasher()
        )
        if let users = tree.children.first(where: { $0.name == "Users" }), let home = users.children.first {
            map.enter([users.id, home.id])
            if collected, let movies = home.children.first(where: { $0.name == "Movies" }), let downloads = home.children.first(where: { $0.name == "Downloads" }) {
                map.collect([movies.id, movies.children[1].id])
                map.collect([downloads.id, downloads.children[0].id])
            }
        }
        return map
    }
}
