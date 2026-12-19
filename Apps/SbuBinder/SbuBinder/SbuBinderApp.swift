import OSLog
import SwiftData
import SwiftUI

@main
struct SbuBinderApp: App {
    /// `nil` when the store cannot be opened: the app says so and leaves the file alone.
    private let container: ModelContainer?
    @State private var library = Library()

    init() {
        let isMadeUp = LaunchMode.isDemo || LaunchMode.isEmpty
        do {
            container = try .binder(inMemory: isMadeUp)
        } catch {
            Logger(subsystem: "dev.sbu.binder", category: "store").error("Cannot open the store: \(error.localizedDescription, privacy: .public)")
            container = nil
        }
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
