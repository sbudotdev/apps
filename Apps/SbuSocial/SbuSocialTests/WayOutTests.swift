import Foundation
import Testing

/// Always a way out: deleting Sbu Social must lift the Shield, so nothing in the app or its
/// extensions may stop you from deleting it.
struct WayOutTests {
    @Test func nothingStopsYouFromDeletingTheApp() throws {
        let app = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let files = try #require(FileManager.default.enumerator(at: app, includingPropertiesForKeys: nil)).compactMap { $0 as? URL }
        let sources = files.filter { $0.pathExtension == "swift" && !$0.path.contains("/build/") && $0.lastPathComponent != "WayOutTests.swift" }
        #expect(sources.count > 40, "The test reads the app's sources")
        for source in sources {
            let text = try String(contentsOf: source, encoding: .utf8)
            #expect(!text.contains("denyAppRemoval"), "\(source.lastPathComponent)")
        }
    }
}
