import Foundation
import SwiftData

/// Every shipped schema, oldest first; add a stage with each new version.
nonisolated enum BinderMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [BinderSchemaV1.self, BinderSchemaV2.self] }
    static var stages: [MigrationStage] { [toOneCollection] }

    /// The collections become one: entries for the same copy add up, so no copy is lost.
    private static let toOneCollection = MigrationStage.custom(
        fromVersion: BinderSchemaV1.self,
        toVersion: BinderSchemaV2.self,
        willMigrate: { context in
            let newestFirst = [SortDescriptor(\BinderSchemaV1.CollectionEntry.updatedAt, order: .reverse)]
            var kept: [[String]: BinderSchemaV1.CollectionEntry] = [:]
            for entry in try context.fetch(FetchDescriptor(sortBy: newestFirst)) {
                let copy = [entry.game, entry.cardID, entry.language, entry.finish]
                if let first = kept[copy] {
                    first.quantity += entry.quantity
                    context.delete(entry)
                } else {
                    kept[copy] = entry
                }
            }
            try context.save()
        },
        didMigrate: nil
    )
}
