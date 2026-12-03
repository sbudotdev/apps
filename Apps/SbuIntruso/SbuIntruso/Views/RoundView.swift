import SbuKit
import SwiftUI

/// The round in play: the screen of the current step, with the way out in the toolbar.
struct RoundView: View {
    let store: GameStore
    let round: Round
    @State private var isConfirmingExit = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SbuTheme.space6) {
                step
            }
            .padding(.horizontal, SbuTheme.space4)
            .padding(.bottom, SbuTheme.space6)
        }
        .scrollBounceBehavior(.basedOnSize)
        .sbuPaper()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Esci") { isConfirmingExit = true }
                    .accessibilityIdentifier("exit")
            }
        }
        .alert("Uscire dal round?", isPresented: $isConfirmingExit) {
            Button("Continua a giocare", role: .cancel) {}
            Button("Esci", role: .destructive, action: store.endRound)
        } message: {
            Text("Si torna alla preparazione con gli stessi giocatori.")
        }
    }

    @ViewBuilder private var step: some View {
        switch round.step {
        case .handOff(let player):
            HandOffView(store: store, round: round, player: player)
                .id(player)
        case .discussion:
            DiscussionView(store: store, round: round, minutes: store.state.settings.timerMinutes)
        case .vote:
            VoteView(store: store, round: round)
        case .guess:
            GuessView(store: store, round: round)
        case .reveal(let outcome):
            RevealView(store: store, round: round, outcome: outcome)
        }
    }
}
