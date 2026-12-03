import SbuKit
import SwiftUI

/// The caught impostor gets one guess at the word, said aloud; the group says if it is right.
struct GuessView: View {
    let store: GameStore
    let round: Round

    private var caught: String { round.accused.map { round.players[$0] } ?? "" }

    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space5) {
            SbuFigure(value: caught, fullStop: .waiting, context: Text("è un intruso"))
            Text("Scoperto, ma può ancora rubare il round dicendo la parola segreta. Un tentativo solo.")
                .font(SbuTheme.body)
                .foregroundStyle(SbuTheme.inkMuted)
            VStack(alignment: .leading, spacing: SbuTheme.space3) {
                Button("Indovinata") { store.updateRound { $0.guess(isRight: true) } }
                    .accessibilityIdentifier("guessRight")
                Button("Sbagliata") { store.updateRound { $0.guess(isRight: false) } }
                    .accessibilityIdentifier("guessWrong")
            }
            .buttonStyle(.bordered)
            .controlSize(.large)
        }
    }
}
