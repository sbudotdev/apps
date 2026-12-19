import SwiftData

extension ModelContainer {
    /// An in-memory store with the sample collection, for previews.
    @MainActor static let preview: ModelContainer = {
        let container = try! ModelContainer.binder(inMemory: true)
        SampleCollection.fill(container.mainContext)
        return container
    }()
}
