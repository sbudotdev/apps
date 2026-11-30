import SbuKit
import SwiftUI

/// Classifica: the winner's total and everyone's, highest first.
struct RankingView: View {
    let store: GameStore
    let match: Match

    private struct Row: Identifiable {
        let id: Int
        let name: String
        let total: Int
    }

    private var rows: [Row] {
        let totals = match.totals
        return match.ranking.map { Row(id: $0, name: match.players[$0], total: totals[$0]) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space5) {
            if let winner = rows.first {
                ScoreFigure(score: winner.total, context: match.players.count > 1 ? "Vince \(winner.name)" : "Punti")
            }
            if match.players.count > 1 {
                SbuListCard(rows) { row in
                    LabeledContent(row.name) {
                        Text(row.total, format: .number).monospacedDigit()
                    }
                    .padding(SbuTheme.space4)
                }
            }
            Button("Nuova partita", action: store.endMatch)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .accessibilityIdentifier("newMatch")
        }
    }
}
