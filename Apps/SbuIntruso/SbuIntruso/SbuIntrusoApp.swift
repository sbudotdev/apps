import SwiftUI

@main
struct SbuIntrusoApp: App {
    init() {
        #if DEBUG
        // UI tests start with no players, groups or custom categories.
        if ProcessInfo.processInfo.arguments.contains("-resetForUITests") {
            try? FileManager.default.removeItem(at: .applicationSupportDirectory.appending(path: "intruso.json"))
        }
        #endif
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
