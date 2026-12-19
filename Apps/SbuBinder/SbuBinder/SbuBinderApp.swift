import SwiftData
import SwiftUI

@main
struct SbuBinderApp: App {
    /// `nil` when the store cannot be opened: the app says so and leaves the file alone.
    private let container: ModelContainer?
    @State private var library = Library()

    init() {
        let isMadeUp = LaunchMode.isDemo || LaunchMode.isEmpty
        container = try? .binder(inMemory: isMadeUp)
        if LaunchMode.isDemo, let container { SampleCollection.fill(container.mainContext) }
    }

    var body: some Scene {
        WindowGroup {
            if let container {
                RootView()
                    .environment(library)
                    .modelContainer(container)
            } else {
                StoreErrorScreen()
            }
        }
    }
}
