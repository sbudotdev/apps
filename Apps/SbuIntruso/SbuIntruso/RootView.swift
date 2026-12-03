import SbuKit
import SwiftUI

/// The game inside the standard Sbu shell: Preparazione, or the round in play.
struct RootView: View {
    @State private var store = GameStore()

    var body: some View {
        SbuAppShell("Sbu Intruso", slug: "intruso", accent: .intruso, appIcon: Image(.appIconArtwork)) {
            Group {
                if let round = store.round {
                    RoundView(store: store, round: round)
                } else {
                    PreparationView(store: store)
                }
            }
            .navigationDestination(for: CategoriesView.Route.self) { _ in CategoriesView(store: store) }
            .navigationDestination(for: CustomCategoryEditor.Route.self) { route in CustomCategoryEditor(store: store, route: route) }
        } settings: {
            SettingsSections(store: store)
        }
    }
}

#Preview("Light") {
    RootView()
}

#Preview("Dark") {
    RootView()
        .preferredColorScheme(.dark)
}
