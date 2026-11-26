import SwiftData

/// The store as shipped in 1.0.
nonisolated enum BinderSchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)
    static var models: [any PersistentModel.Type] { [CardCollection.self, CollectionEntry.self] }
}
