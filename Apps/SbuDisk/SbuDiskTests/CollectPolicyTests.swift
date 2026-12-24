import Testing
@testable import SbuDisk

struct CollectPolicyTests {
    private let policy = CollectPolicy(appPath: "/Applications/Sbu Disk.app", homePath: "/Users/giulia")

    @Test(arguments: [
        "/", "/System", "/System/Library/Fonts/Helvetica.ttc", "/Library", "/Library/Caches/x", "/usr/local/bin/tool",
        "/private/var/folders/ab", "/bin/ls", "/Applications", "/Users", "/Users/Shared", "/Users/altro", "/Volumes",
        "/Users/giulia", "/Users/giulia/Library", "/Users/giulia/Documents", "/Users/giulia/Desktop", "/Users/giulia/Downloads",
        "/Applications/Sbu Disk.app", "/Applications/Sbu Disk.app/Contents/MacOS/SbuDisk",
    ])
    func systemFoldersAndTheAppStay(path: String) {
        #expect(!policy.canCollect(path: path, kind: .folder))
    }

    @Test(arguments: [
        "/Applications/Giochi.app", "/Users/giulia/Movies/film.mov", "/Users/giulia/Library/Caches", "/Users/giulia/Documents/Tesi.pages",
        "/Volumes/Esterno/System", "/Volumes/Esterno/Library/x", "/Users/Shared/vecchio.zip", "/opt/homebrew/Cellar", "/Systematic",
    ])
    func theUsersThingsCanGo(path: String) {
        #expect(policy.canCollect(path: path, kind: .file))
    }

    @Test func aFolderThatHoldsTheAppStays() {
        let policy = CollectPolicy(appPath: "/Users/giulia/Downloads/Prove/Sbu Disk.app", homePath: "/Users/giulia")
        #expect(!policy.canCollect(path: "/Users/giulia/Downloads/Prove", kind: .folder))
        #expect(policy.canCollect(path: "/Users/giulia/Downloads/Altro", kind: .folder))
    }

    @Test(arguments: [DiskNode.Kind.hiddenSpace, .unreadable])
    func whatIsNotAFileStays(kind: DiskNode.Kind) {
        #expect(!policy.canCollect(path: "/Users/giulia/Movies/x", kind: kind))
    }

    @Test func theFolderOfTheMapStays() {
        #expect(!policy.canCollect(path: "/Users/giulia/Movies", kind: .folder, isScanRoot: true))
    }
}
