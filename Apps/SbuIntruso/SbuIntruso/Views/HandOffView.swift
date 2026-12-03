import SbuKit
import SwiftUI

/// Passa il telefono: the named player presses and holds to see the word, or that they are the impostor,
/// releases to hide it, and passes the phone on.
struct HandOffView: View {
    let store: GameStore
    let round: Round
    let player: Int
    @State private var isHolding = false
    @State private var hasSeen = false

    private var isLast: Bool { player == round.players.count - 1 }

    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space5) {
            SbuFigure(
                value: round.players[player],
                fullStop: .waiting,
                context: Text("Passa il telefono a \(round.players[player])"),
                accessibilityLabel: Text("Passa il telefono a \(round.players[player])")
            )
            card
            Button(isLast ? "Inizia la discussione" : "Passa a \(round.players[player + 1])") {
                store.updateRound { $0.passPhone() }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(!hasSeen || isHolding)
            .accessibilityIdentifier("pass")
        }
    }

    /// Shown only while held; VoiceOver reads the role only during the hold too.
    private var card: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space2) {
            if isHolding {
                switch round.role(of: player) {
                case .crew(let secret):
                    Text(secret)
                        .font(.sbuTitle)
                        .foregroundStyle(SbuTheme.ink)
                case .impostor(let hint):
                    Text("Sei l'intruso")
                        .font(.sbuTitle)
                        .foregroundStyle(SbuTheme.ink)
                    if let hint {
                        Text("Indizio: \(hint)")
                            .font(SbuTheme.body)
                            .foregroundStyle(SbuTheme.inkMuted)
                    }
                }
            } else {
                Label("Tieni premuto per vedere. Lascia per nasconderlo.", systemImage: "hand.tap")
                    .font(SbuTheme.body)
                    .foregroundStyle(SbuTheme.inkMuted)
            }
        }
        .frame(maxWidth: .infinity, minHeight: SbuTheme.gridCell * 6, alignment: .leading)
        .padding(SbuTheme.space4)
        .background(SbuTheme.surfaceRaised, in: .rect(cornerRadius: SbuTheme.radiusCard))
        .overlay(RoundedRectangle(cornerRadius: SbuTheme.radiusCard).strokeBorder(SbuTheme.line))
        .contentShape(.rect)
        .onLongPressGesture(minimumDuration: .infinity, maximumDistance: .infinity) {} onPressingChanged: { pressing in
            isHolding = pressing
            if pressing {
                hasSeen = true
                AccessibilityNotification.Announcement(roleText).post()
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isHolding ? Text(roleText) : Text("Il tuo ruolo"))
        .accessibilityHint("Tieni premuto due volte per vederlo, lascia per nasconderlo.")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("hold")
        .sbuHaptic(.tick, trigger: isHolding)
    }

    private var roleText: String {
        switch round.role(of: player) {
        case .crew(let secret): secret
        case .impostor(let hint?): String(localized: "Sei l'intruso. Indizio: \(hint)")
        case .impostor(nil): String(localized: "Sei l'intruso")
        }
    }
}
