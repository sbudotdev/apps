import SbuKit
import SwiftUI

/// Gioca: the Record, a game with friends or alone, and the daily game.
struct HomeView: View {
    let store: GameStore
    @Binding var isChoosingPlayers: Bool

    private var cartiglio: String {
        ["Sbu", "Rewind", Date.now.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))].joined(separator: " · ")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SbuTheme.space6) {
                SbuScreenTitle(verbatim: "Rewind", cartiglio: cartiglio)
                if store.record == 0 {
                    SbuEmpty(sentence: "Registra una frase, imitala al contrario e scopri quanto ti avvicini.")
                } else {
                    ScoreFigure(score: store.record, context: "Record")
                }
                VStack(alignment: .leading, spacing: SbuTheme.space3) {
                    Button("Partita") { isChoosingPlayers = true }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                    daily
                }
            }
            .padding(.horizontal, SbuTheme.space4)
            .padding(.bottom, SbuTheme.space6)
        }
        .sbuPaper()
    }

    @ViewBuilder private var daily: some View {
        if let score = store.dailyScore() {
            HStack(spacing: SbuTheme.space3) {
                Text("Partita del giorno: \(score)")
                    .font(SbuTheme.body)
                    .foregroundStyle(SbuTheme.inkMuted)
                ShareLink(item: DailyShare.text(score: score)) {
                    Label("Condividi", systemImage: "square.and.arrow.up")
                }
            }
        } else {
            Button("Partita del giorno") { store.startDaily() }
                .buttonStyle(.bordered)
                .controlSize(.large)
        }
    }
}

#Preview("Light") {
    NavigationStack { HomeView(store: GameStore(defaults: UserDefaults(suiteName: "preview.home")!), isChoosingPlayers: .constant(false)) }
}

#Preview("Dark") {
    NavigationStack { HomeView(store: GameStore(defaults: UserDefaults(suiteName: "preview.home")!), isChoosingPlayers: .constant(false)) }
        .preferredColorScheme(.dark)
}
