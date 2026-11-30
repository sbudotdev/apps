import SbuKit
import SwiftUI

/// Svelamento: the imitation played backwards, then the original, and the score. The clip can be shared.
struct RevealView: View {
    let store: GameStore
    let match: Match
    let player: Int
    let original: AudioClip
    let deck: AudioDeck

    @State private var reversed: AudioClip?
    /// Bumps when the reveal starts: the `dot` haptic as the score appears.
    @State private var revealed = 0
    @State private var shareURL: URL?

    private var score: Int { match.round.scores[player] ?? 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space5) {
            ScoreFigure(score: score, isRecord: store.lastAttemptBeatRecord, context: "\(match.players[player])")
                .sbuHaptic(.dot, trigger: revealed)
            if let phrase = match.round.phrase {
                Text("Era: «\(phrase)»")
                    .font(SbuTheme.body)
                    .foregroundStyle(SbuTheme.ink)
            }
            if match.kind == .daily, !match.isPhoneVoiceDefault {
                Text("Il telefono ha usato un'altra voce: questo punteggio non si confronta con quello degli altri.")
                    .font(SbuTheme.footnote)
                    .foregroundStyle(SbuTheme.inkMuted)
            }
            VStack(alignment: .leading, spacing: SbuTheme.space3) {
                Button("Senti la tua", systemImage: "play.fill") { if let reversed { deck.play(reversed) } }
                Button("Senti l'originale", systemImage: "play.fill") { deck.play(original) }
            }
            .buttonStyle(.bordered)
            .disabled(reversed == nil)
            VStack(alignment: .leading, spacing: SbuTheme.space3) {
                if let shareURL {
                    ShareLink(item: shareURL) { Label("Condividi", systemImage: "square.and.arrow.up") }
                }
                if match.kind == .daily {
                    ShareLink(item: DailyShare.text(score: score)) { Label("Condividi il risultato", systemImage: "text.bubble") }
                }
            }
            Button("Prossimo") {
                deck.stop()
                store.next()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .accessibilityIdentifier("next")
        }
        .task(id: player) { await reveal() }
    }

    /// Loads the imitation, writes it backwards as m4a for sharing, and plays it, then the original.
    private func reveal() async {
        revealed += 1
        guard let url = store.imitationURL(player: player), let attempt = try? AudioClip(contentsOf: url) else { return }
        let clip = attempt.reversed
        reversed = clip
        // A slash or colon in a name would turn into a folder in the path.
        let name = match.players[player].replacingOccurrences(of: "[/:]", with: "-", options: .regularExpression)
        let share = store.clips.appending(path: "Rewind \(name) \(match.roundIndex + 1).m4a")
        if (try? clip.write(to: share)) != nil { shareURL = share }
        deck.play(clip) { deck.play(original) }
    }
}
