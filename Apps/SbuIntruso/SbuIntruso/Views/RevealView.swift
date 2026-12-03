import SbuKit
import SwiftUI

/// Rivelazione: the impostors and the secret, who won, and the next round in one tap.
struct RevealView: View {
    let store: GameStore
    let round: Round
    let outcome: Round.Outcome
    @State private var isShowingClosure = false

    private var impostorNames: String {
        round.impostors.sorted().map { round.players[$0] }.formatted(.list(type: .and))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space5) {
            switch round.secret {
            case .word(let word, _):
                SbuFigure(value: word.word, context: Text(round.impostors.count == 1 ? "L'intruso era \(impostorNames)" : "Gli intrusi erano \(impostorNames)"))
            case .question(let pair):
                SbuFigure(value: impostorNames, context: Text(round.impostors.count == 1 ? "era l'intruso" : "erano gli intrusi"))
                VStack(alignment: .leading, spacing: SbuTheme.space2) {
                    Text("Tutti: \(pair.crew)")
                    Text("Intruso: \(pair.impostor)")
                }
                .font(SbuTheme.body)
                .foregroundStyle(SbuTheme.ink)
            }
            Text(verdict)
                .font(SbuTheme.body)
                .foregroundStyle(SbuTheme.ink)
            VStack(alignment: .leading, spacing: SbuTheme.space3) {
                Button("Nuovo round", action: store.deal)
                    .buttonStyle(.borderedProminent)
                    .accessibilityIdentifier("newRound")
                Button("Fine", action: store.endRound)
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("end")
            }
            .controlSize(.large)
        }
        .sbuClosure($isShowingClosure, word: "Scoperto")
        .onAppear { isShowingClosure = outcome == .crewWins }
    }

    private var verdict: LocalizedStringKey {
        let accused = round.accused.map { round.players[$0] } ?? ""
        return switch outcome {
        case .crewWins: "L'intruso è stato scoperto: vince il gruppo."
        case .impostorGuessed: "\(accused) ha indovinato la parola: vince l'intruso."
        case .impostorEscaped: "Il gruppo ha accusato \(accused): vince l'intruso."
        }
    }
}
