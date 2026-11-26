import Foundation
import SwiftData

extension ModelContainer {
    /// The collections, in Application Support, on this iPhone only. Kept apart from the catalogs, which
    /// are read-only files in the bundle. The model follows CloudKit's rules, so opt-in iCloud sync
    /// (ADR-0008) needs no migration later.
    static func binder(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema(versionedSchema: BinderSchemaV1.self)
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory, cloudKitDatabase: .none)
        return try ModelContainer(for: schema, migrationPlan: BinderMigrationPlan.self, configurations: configuration)
    }
}
