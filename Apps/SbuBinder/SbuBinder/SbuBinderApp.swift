import SwiftData
import SwiftUI

@main
struct SbuBinderApp: App {
    private let container: ModelContainer
    @State private var library = Library()

    init() {
        do {
            if LaunchMode.isDemo {
                container = try .binder(inMemory: true)
                let collection = CardCollection(name: String(localized: "Raccoglitore blu"))
                container.mainContext.insert(collection)
                SampleCollection.fill(collection, in: container.mainContext)
            } else if LaunchMode.isEmpty {
                container = try .binder(inMemory: true)
            } else {
                container = try .binder()
            }
        } catch {
            fatalError("Sbu Binder cannot open its store: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(library)
        }
        .modelContainer(container)
    }
}
