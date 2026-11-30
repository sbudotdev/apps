import SbuKit
import SwiftUI

/// The big ink button that starts and stops the microphone. When the microphone is refused, the way to Settings.
struct RecordButton: View {
    let deck: AudioDeck
    var title: LocalizedStringKey = "Registra"
    let start: () -> Void

    @Environment(\.openURL) private var openURL

    var body: some View {
        if deck.permission == .denied {
            SbuEmpty(sentence: "Per giocare serve il microfono.") {
                Button("Apri Impostazioni") {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                .buttonStyle(.borderedProminent)
            }
        } else {
            Button(action: tap) {
                Label(deck.isRecording ? "Ferma" : title, systemImage: deck.isRecording ? "stop.fill" : "mic.fill")
                    .font(SbuTheme.headline)
                    .frame(maxWidth: .infinity, minHeight: SbuTheme.gridCell * 3)
                    .foregroundStyle(SbuTheme.paper)
                    .background(SbuTheme.ink, in: .rect(cornerRadius: SbuTheme.radiusCard))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("record")
            .sbuHaptic(.tick, trigger: deck.recordingTicks)
        }
    }

    private func tap() {
        if deck.isRecording {
            deck.stopRecording()
            return
        }
        Task {
            if await deck.requestPermission() { start() }
        }
    }
}

#Preview("Light") {
    RecordButton(deck: AudioDeck()) {}
        .padding(SbuTheme.space4)
        .sbuPaper()
}

#Preview("Dark") {
    RecordButton(deck: AudioDeck()) {}
        .padding(SbuTheme.space4)
        .sbuPaper()
        .preferredColorScheme(.dark)
}
