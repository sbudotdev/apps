import SbuKit
import SwiftUI

/// The Settings window: the rules, the formats a search reads, the cache, and what Sbu promises.
struct SettingsView: View {
    @AppStorage("settingsTab") private var tab = "rules"

    var body: some View {
        TabView(selection: $tab) {
            Tab("Regole", systemImage: "list.number", value: "rules") { RulesSettings().tint(SbuTheme.ink) }
            Tab("Formati", systemImage: "photo.stack", value: "formats") { FormatsSettings().tint(SbuTheme.ink) }
            Tab("Cache", systemImage: "internaldrive", value: "cache") { CacheSettings().tint(SbuTheme.ink) }
            Tab("Sbu", systemImage: "square.fill", value: "about") { AboutSettings().tint(SbuTheme.ink) }
        }
        .frame(width: SbuTheme.gridCell * 20)
        .scenePadding()
    }
}

#Preview("Light") {
    SettingsView()
        .environment(CleanModel.preview)
}

#Preview("Dark") {
    SettingsView()
        .environment(CleanModel.preview)
        .preferredColorScheme(.dark)
}
