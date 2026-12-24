import SbuKit
import SwiftUI

/// The Settings window: shortcuts, edges, general.
struct SettingsView: View {
    var body: some View {
        TabView {
            Tab("Scorciatoie", systemImage: "keyboard") {
                ShortcutSettings()
            }
            Tab("Bordi", systemImage: "rectangle.dashed") {
                EdgeSettingsView()
            }
            Tab("Generale", systemImage: "gearshape") {
                GeneralSettings()
            }
        }
        .frame(width: 520, height: 560)
        .tint(SbuTheme.ink)
    }
}

// The previews stand on the fakes, which a release build does not carry.
#if DEBUG
#Preview("Light") {
    SettingsView()
        .environment(SnapModel.preview)
}

#Preview("Dark") {
    SettingsView()
        .environment(SnapModel.preview)
        .preferredColorScheme(.dark)
}
#endif
