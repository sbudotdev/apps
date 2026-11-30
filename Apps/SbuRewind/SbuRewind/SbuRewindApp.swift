import SwiftUI

@main
struct SbuRewindApp: App {
    init() {
        #if DEBUG
        // UI tests start with no game, no players and no Record.
        if ProcessInfo.processInfo.arguments.contains("-resetForUITests"), let domain = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: domain)
        }
        #endif
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
