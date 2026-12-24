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

#Preview("Light") {
    SettingsView()
        .environment(SnapModel.preview)
}

#Preview("Dark") {
    SettingsView()
        .environment(SnapModel.preview)
        .preferredColorScheme(.dark)
}
