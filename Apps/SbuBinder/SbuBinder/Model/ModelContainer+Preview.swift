import SwiftData

extension ModelContainer {
    /// An in-memory store with one collection, for previews.
    @MainActor static let preview: ModelContainer = {
        let container = try! ModelContainer.binder(inMemory: true)
        container.mainContext.insert(CardCollection.preview)
        SampleCollection.fill(CardCollection.preview, in: container.mainContext)
        return container
    }()
}
