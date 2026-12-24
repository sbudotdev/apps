import SbuKit
import SwiftUI

@main
struct SbuDiskApp: App {
    @State private var model = DiskModel()

    private static var launchBehavior: SceneLaunchBehavior {
        #if DEBUG
        if DebugSnapshots.isRequested {
            DebugSnapshots.runIfRequested()
            return .suppressed
        }
        // Unit tests are hosted by the app: no window on a Mac shared with other work.
        if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil { return .suppressed }
        #endif
        return .automatic
    }

    var body: some Scene {
        Window("Sbu Disk", id: "main") {
            RootView()
                .environment(model)
                .environment(\.sbuAccent, .docs)
        }
        .defaultSize(width: 980, height: 800)
        .defaultLaunchBehavior(Self.launchBehavior)
        .commands { DiskCommands(model: model) }

        Settings {
            SettingsView(settings: model.settings)
                .environment(\.sbuAccent, .docs)
        }
    }
}
