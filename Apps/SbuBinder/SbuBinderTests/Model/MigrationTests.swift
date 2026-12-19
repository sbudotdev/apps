import Foundation
import SwiftData
import Testing
@testable import SbuBinder

@MainActor
struct MigrationTests {
    /// A copy of the store written by 1.0, in a folder of its own.
    private func oldStore() throws -> URL {
        let fixture = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appending(path: "Fixtures/binder-1.0.store")
        let folder = URL.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let store = folder.appending(path: "binder.store")
        try FileManager.default.copyItem(at: fixture, to: store)
        return store
    }

    @Test func everyCopyOfEveryCollectionIsKept() throws {
        let container = try ModelContainer.binder(url: oldStore())
        let entries = try container.mainContext.fetch(FetchDescriptor<CollectionEntry>())
        #expect(entries.reduce(0) { $0 + $1.quantity } == 7)
        #expect(entries.count == 3)
        #expect(entries.first { $0.cardID == "1" && $0.finish == "normal" }?.quantity == 5)
        #expect(entries.allSatisfy { $0.condition == "NM" && $0.price == nil })
    }

    @Test func theOldStoreIsCopiedOnceBeforeTheMigration() throws {
        let store = try oldStore()
        let before = try Data(contentsOf: store)
        _ = try ModelContainer.binder(url: store)
        _ = try ModelContainer.binder(url: store)
        #expect(try Data(contentsOf: StoreBackup.folder(for: store).appending(path: "binder.store")) == before)
    }

    @Test func theModelWorksWithCloudKit() throws {
        let schema = Schema(versionedSchema: BinderSchemaV2.self)
        let url = URL.temporaryDirectory.appending(path: "cloud-\(UUID().uuidString).store")
        let configuration = ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .private("iCloud.dev.sbu.binder"))
        _ = try ModelContainer(for: schema, configurations: configuration)
    }
}
