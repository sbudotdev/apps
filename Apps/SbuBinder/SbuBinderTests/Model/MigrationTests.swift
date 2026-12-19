import Foundation
import SQLite3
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

    /// The 1.0 store with its latest edit (card 2 from 1 copy to 4) only in the `-wal` file, as a killed app leaves it.
    private func storeWithEditInJournal() throws -> URL {
        let origin = try oldStore()
        var database: OpaquePointer?
        try #require(sqlite3_open(origin.path(percentEncoded: false), &database) == SQLITE_OK)
        defer { sqlite3_close(database) }
        // Journal mode and checkpointing set first, so the update stays in the journal.
        try #require(sqlite3_exec(database, "PRAGMA journal_mode=WAL; PRAGMA wal_autocheckpoint=0; UPDATE ZCOLLECTIONENTRY SET ZQUANTITY = 4 WHERE ZCARDID = '2';", nil, nil, nil) == SQLITE_OK)
        // Copied while the connection is open: closing it would fold the journal into the store.
        let folder = URL.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let store = folder.appending(path: "binder.store")
        for suffix in ["", "-wal", "-shm"] {
            try FileManager.default.copyItem(at: origin.deletingLastPathComponent().appending(path: "binder.store" + suffix),
                                             to: folder.appending(path: "binder.store" + suffix))
        }
        return store
    }

    @Test func aCopyOnlyInTheJournalIsKept() throws {
        let store = try storeWithEditInJournal()
        let journal = store.deletingLastPathComponent().appending(path: "binder.store-wal")
        #expect(try Data(contentsOf: journal).count > 0)
        let container = try ModelContainer.binder(url: store)
        let entries = try container.mainContext.fetch(FetchDescriptor<CollectionEntry>())
        #expect(entries.reduce(0) { $0 + $1.quantity } == 10)
        #expect(entries.first { $0.cardID == "2" }?.quantity == 4)
    }

    @Test func aFileThatIsNotADatabaseIsNotOpenedAndNotChanged() throws {
        let folder = URL.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let store = folder.appending(path: "binder.store")
        let garbage = Data("not a database, only text".utf8)
        try garbage.write(to: store)
        #expect(throws: (any Error).self) { try ModelContainer.binder(url: store) }
        #expect(try Data(contentsOf: store) == garbage)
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
