import SbuKit
import SwiftUI

/// The game inside the standard Sbu shell: Gioca, or the game in play.
struct RootView: View {
    @State private var store = GameStore()
    @State private var deck = AudioDeck()
    @State private var isChoosingPlayers = false

    var body: some View {
        SbuAppShell("Sbu Rewind", slug: "rewind", accent: .rewind, appIcon: Image(.appIconArtwork)) {
            Group {
                if let match = store.match {
                    MatchView(store: store, match: match, deck: deck)
                } else {
                    HomeView(store: store, isChoosingPlayers: $isChoosingPlayers)
                }
            }
            .navigationDestination(isPresented: $isChoosingPlayers) { PlayersView(store: store) }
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
