import Foundation
import SwiftData

extension ModelContainer {
    /// The collection, in Application Support, on this iPhone only. Kept apart from the catalogs, which
    /// are read-only files in the bundle. The model follows CloudKit's rules, so opt-in iCloud sync
    /// (ADR-0008) needs no migration later.
    /// - Parameter url: Another place for the store, for the migration tests.
    static func binder(inMemory: Bool = false, url: URL? = nil) throws -> ModelContainer {
        let schema = Schema(versionedSchema: BinderSchemaV2.self)
        let configuration = if let url {
            ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
        } else {
            ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory, cloudKitDatabase: .none)
        }
        if !inMemory { try StoreBackup.copyOnce(configuration.url) }
        return try ModelContainer(for: schema, migrationPlan: BinderMigrationPlan.self, configurations: configuration)
    }
}
