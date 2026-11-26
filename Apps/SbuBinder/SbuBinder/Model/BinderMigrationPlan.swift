import SwiftData

/// Every shipped schema, oldest first; add a stage with each new version.
nonisolated enum BinderMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [BinderSchemaV1.self] }
    static var stages: [MigrationStage] { [] }
}
