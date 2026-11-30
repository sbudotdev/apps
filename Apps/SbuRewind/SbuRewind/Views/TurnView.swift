import SbuKit
import SwiftUI

/// Turno: the player listens to the phrase backwards as often as they like, records the imitation, and confirms it.
struct TurnView: View {
    let store: GameStore
    let match: Match
    let player: Int
    let original: AudioClip
    let deck: AudioDeck

    @State private var attempt: AudioClip?
    @State private var isLooping = false
    @State private var isSlow = false
    @State private var isScoring = false
    @State private var message: LocalizedStringKey?

    /// The player's last confirmed score in this game; 0 before they play.
    private var lastScore: Int? {
        match.rounds[..<match.roundIndex].reversed().lazy.compactMap { $0.scores[player] }.first
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space5) {
            ScoreFigure(score: lastScore ?? 0, context: match.kind == .party ? "Passa il telefono a \(match.players[player])" : roundLabel)
            HStack(spacing: SbuTheme.space3) {
                Button(deck.isPlaying ? "Ferma" : "Ascolta al contrario", systemImage: deck.isPlaying ? "stop.fill" : "backward.fill") {
                    deck.isPlaying ? deck.stop() : deck.play(original, reversed: true, slow: isSlow, loop: isLooping)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("listen")
            }
            Toggle("Loop", isOn: $isLooping)
            Toggle("Lento", isOn: $isSlow)
            RecordButton(deck: deck, title: attempt == nil ? "Registra" : "Rifai", start: record)
            Waveform(clip: attempt)
            if let message {
                Text(message)
                    .font(SbuTheme.body)
                    .foregroundStyle(SbuTheme.ink)
            }
            Button("Conferma", action: confirm)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(attempt == nil || deck.isRecording || isScoring)
                .accessibilityIdentifier("confirm")
        }
        .onChange(of: isLooping) { deck.stop() }
        .onChange(of: isSlow) { deck.stop() }
        .onChange(of: deck.wasInterrupted) { if deck.wasInterrupted { message = "Registrazione interrotta. Rifalla." } }
    }

    private var roundLabel: LocalizedStringKey {
        match.kind == .daily ? "Partita del giorno" : "Frase \(match.roundIndex + 1) di \(match.rounds.count)"
    }

    private func record() {
        guard let url = store.imitationURL(player: player) else { return }
        attempt = nil
        message = nil
        deck.record(to: url, imitating: store.originalURL) { success in
            guard success, let recorded = try? AudioClip(contentsOf: url) else { return }
            attempt = recorded
        }
    }

    private func confirm() {
        guard let attempt else { return }
        deck.stop()
        isScoring = true
        let original = original
        Task {
            let result = await Task.detached { () -> Int? in try? Scorer().score(original: original, imitation: attempt) }.value
            isScoring = false
            if let result {
                store.confirmAttempt(score: result)
            } else {
                self.attempt = nil
                message = "Non ho sentito niente. Riprova."
            }
        }
    }
}
