import SbuKit
import SwiftUI

@main
struct SbuSnapApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    /// A menu bar app shows nothing at launch: the welcome opens only while the permission is missing.
    private var welcomeAtLaunch: SceneLaunchBehavior {
        delegate.model.isTrusted || AppDelegate.isQuiet ? .suppressed : .presented
    }

    var body: some Scene {
        @Bindable var model = delegate.model

        MenuBarExtra(isInserted: $model.showsIcon) {
            SnapPanel()
                .environment(model)
                .environment(\.sbuAccent, .authenticator)
        } label: {
            Image(systemName: "rectangle.split.2x2")
                .accessibilityLabel(Text(verbatim: "Sbu Snap"))
        }
        .menuBarExtraStyle(.window)

        Window("Benvenuto", id: WelcomeView.windowID) {
            WelcomeView()
                .environment(model)
                .environment(\.sbuAccent, .authenticator)
        }
        .windowResizability(.contentSize)
        .windowStyle(.hiddenTitleBar)
        .defaultLaunchBehavior(welcomeAtLaunch)

        Settings {
            SettingsView()
                .environment(model)
                .environment(\.sbuAccent, .authenticator)
        }
    }
}
