import SbuKit
import SwiftUI

/// Voto: the group votes aloud and taps the accused.
struct VoteView: View {
    private struct Candidate: Identifiable {
        let id: Int
        let name: String
    }

    let store: GameStore
    let round: Round
    @State private var accused: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space5) {
            SbuFigure(value: round.impostors.count.formatted(), fullStop: .waiting, context: Text(round.impostors.count == 1 ? "intruso da scoprire" : "intrusi da scoprire"))
            Text("Il gruppo vota a voce. Poi tocca il nome di chi è accusato.")
                .font(SbuTheme.body)
                .foregroundStyle(SbuTheme.inkMuted)
            SbuListCard(round.players.indices.map { Candidate(id: $0, name: round.players[$0]) }) { candidate in
                Button {
                    accused = candidate.id
                } label: {
                    HStack(spacing: SbuTheme.space3) {
                        SbuRowMark(filled: accused == candidate.id)
                        Text(candidate.name)
                            .foregroundStyle(SbuTheme.ink)
                        Spacer()
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(accused == candidate.id ? .isSelected : [])
            }
            Button("Rivela") {
                if let accused { store.updateRound { $0.vote(accused: accused) } }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(accused == nil)
            .accessibilityIdentifier("reveal")
        }
    }
}
