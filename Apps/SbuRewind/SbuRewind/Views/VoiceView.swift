import SbuKit
import SwiftUI

/// Voce: the player of the round records a phrase of their own, or reads one from the list.
struct VoiceView: View {
    let store: GameStore
    let match: Match
    let deck: AudioDeck

    @State private var clip: AudioClip?
    @State private var message: LocalizedStringKey?

    private var voiceName: String { match.round.voice.map { match.players[$0] } ?? "" }

    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space5) {
            Text("\(voiceName), fai da Voce")
                .font(SbuTheme.title2)
                .foregroundStyle(SbuTheme.ink)
            Text("Registra una frase senza farla sentire agli altri. Poi passa il telefono.")
                .font(SbuTheme.body)
                .foregroundStyle(SbuTheme.inkMuted)
            if let phrase = match.round.phrase {
                Text("«\(phrase)»")
                    .font(SbuTheme.headline)
                    .foregroundStyle(SbuTheme.ink)
                    .accessibilityIdentifier("phrase")
            }
            Button("Frase a caso", systemImage: "shuffle") { store.choosePhrase(store.randomPhrase()) }
                .buttonStyle(.bordered)
            RecordButton(deck: deck, start: record)
            Waveform(clip: clip)
            if let message {
                Text(message)
                    .font(SbuTheme.body)
                    .foregroundStyle(SbuTheme.ink)
            }
            HStack {
                Button("Ascolta", systemImage: "play.fill") { if let clip { deck.play(clip) } }
                    .buttonStyle(.bordered)
                Spacer()
                Button("Avanti") {
                    deck.stop()
                    store.confirmOriginal()
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("next")
            }
            .disabled(clip == nil || deck.isRecording)
        }
        .onChange(of: deck.wasInterrupted) { if deck.wasInterrupted { message = "Registrazione interrotta. Rifalla." } }
    }

    private func record() {
        guard let url = store.originalURL else { return }
        clip = nil
        message = nil
        deck.record(to: url) { success in
            guard success, let recorded = try? AudioClip(contentsOf: url) else { return }
            if recorded.trimmingSilence().duration >= Scorer.minimumVoice {
                clip = recorded
            } else {
                message = "Non ho sentito niente. Riprova."
            }
        }
    }
}
