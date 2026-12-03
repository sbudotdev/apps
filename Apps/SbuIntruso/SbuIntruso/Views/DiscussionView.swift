import SbuKit
import SwiftUI

/// Discussione: who starts, drawn at random, and the optional countdown.
struct DiscussionView: View {
    let store: GameStore
    let round: Round
    /// 0 when the timer is off.
    let minutes: Int
    /// An absolute end: the countdown stays right if the app goes to the background.
    @State private var end: Date

    init(store: GameStore, round: Round, minutes: Int) {
        self.store = store
        self.round = round
        self.minutes = minutes
        _end = State(initialValue: .now.addingTimeInterval(Double(minutes * 60)))
    }

    private var firstSpeaker: String { round.players[round.firstSpeaker] }

    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space5) {
            if minutes > 0 {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    let remaining = max(0, end.timeIntervalSince(context.date).rounded(.up))
                    SbuFigure(
                        value: Duration.seconds(remaining).formatted(.time(pattern: .minuteSecond)),
                        fullStop: remaining == 0 ? .set : .waiting,
                        context: Text("Inizia \(firstSpeaker), estratto a caso")
                    )
                    .sbuHaptic(.dot, trigger: remaining == 0)
                }
            } else {
                SbuFigure(value: firstSpeaker, context: Text("inizia, estratto a caso"))
            }
            Text("A turno, ognuno dice una parola sola sul segreto. L'intruso deve bluffare.")
                .font(SbuTheme.body)
                .foregroundStyle(SbuTheme.inkMuted)
            Button("Vota") { store.updateRound { $0.startVote() } }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .accessibilityIdentifier("vote")
        }
    }
}
