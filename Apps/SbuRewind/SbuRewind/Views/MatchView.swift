import SbuKit
import SwiftUI

/// The game in play: the screen of the current step, with the way out in the toolbar.
/// Loads the original of the round, and has the phone read it when no one is the Voice.
struct MatchView: View {
    let store: GameStore
    let match: Match
    let deck: AudioDeck

    @State private var original: AudioClip?
    /// The phone has no voice for the game's language, or the synthesis failed.
    @State private var isPhoneVoiceMissing = false
    @State private var isConfirmingExit = false

    /// Changes whenever the round needs its original loaded again.
    private var originalKey: String { "\(match.roundIndex)-\(match.step == .voice)" }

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
        .sbuClosure(Bindable(store).isShowingClosure, word: "Battuto")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                if match.step == .finished {
                    Button("Fine", action: store.endMatch)
                } else {
                    Button("Esci") { isConfirmingExit = true }
                }
            }
        }
        .alert("Uscire dalla partita?", isPresented: $isConfirmingExit) {
            Button("Continua a giocare", role: .cancel) {}
            Button("Esci", role: .destructive, action: store.endMatch)
        } message: {
            Text("La partita finisce qui.")
        }
        .task(id: originalKey) { await loadOriginal() }
        .onDisappear(perform: deck.stop)
    }

    @ViewBuilder private var step: some View {
        switch match.step {
        case .voice:
            VoiceView(store: store, match: match, deck: deck)
        case let .turn(player):
            if let original {
                TurnView(store: store, match: match, player: player, original: original, deck: deck)
            } else if isPhoneVoiceMissing {
                SbuEmpty(sentence: "Il telefono non riesce a leggere la frase. Controlla le voci in Impostazioni > Accessibilità > Contenuto letto ad alta voce, oppure esci dalla partita.") {
                    Button("Riprova") { Task { await loadOriginal() } }
                        .buttonStyle(.borderedProminent)
                }
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, minHeight: SbuTheme.gridCell * 6)
            }
        case let .reveal(player):
            if let original {
                RevealView(store: store, match: match, player: player, original: original, deck: deck)
            }
        case .finished:
            RankingView(store: store, match: match)
        }
    }

    private func loadOriginal() async {
        original = nil
        isPhoneVoiceMissing = false
        guard match.step != .voice, match.step != .finished, let url = store.originalURL else { return }
        if let clip = try? AudioClip(contentsOf: url), !clip.samples.isEmpty {
            original = clip
        } else if match.isPhoneVoice {
            guard let phrase = match.round.phrase,
                  let reading = await PhoneVoice.read(phrase, language: match.language ?? store.language) else {
                isPhoneVoiceMissing = true
                return
            }
            try? reading.clip.write(to: url)
            if !reading.isDefaultVoice { store.setPhoneVoiceDefault(false) }
            original = reading.clip
        } else {
            // The system cleared the caches: the Voice records the phrase again.
            store.restartRound()
        }
    }
}
