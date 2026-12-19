import SwiftData

/// One collection: every entry is in it, and each has a condition and a price of its own.
nonisolated enum BinderSchemaV2: VersionedSchema {
    static let versionIdentifier = Schema.Version(2, 0, 0)
    static var models: [any PersistentModel.Type] { [CollectionEntry.self] }
}
