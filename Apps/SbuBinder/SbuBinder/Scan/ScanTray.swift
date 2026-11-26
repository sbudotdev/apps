import SbuKit
import SwiftUI

/// The bottom of the scanner between cards: what to do, the cards saved in this session (latest first)
/// and "Annulla" for the last one.
struct ScanTray: View {
    @Bindable var model: ScanModel

    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space3) {
            Text(hint)
                .font(.subheadline)
                .foregroundStyle(SbuTheme.inkMuted)
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .center, spacing: SbuTheme.space3) {
                HStack(alignment: .firstTextBaseline, spacing: SbuTheme.space1) {
                    Text("\(model.savedCount) salvate")
                        .font(.title3.weight(.semibold))
                        .monospacedDigit()
                    SbuFullStop(model.savedCount > 0 ? .set : .waiting, size: .mark)
                }
                .fixedSize()
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("\(model.savedCount) salvate in questa sessione"))
                .accessibilityIdentifier("sessionCount")
                ScrollView(.horizontal) {
                    HStack(spacing: SbuTheme.space1) {
                        ForEach(Array(model.sessionSaves.prefix(12).enumerated()), id: \.offset) { _, id in
                            CardThumbnail(cardID: id, width: 28)
                        }
                    }
                }
                .scrollIndicators(.hidden)
                .accessibilityHidden(true)
                if model.lastSaved != nil {
                    // Its own key: "Annulla" alone is Cancel in the alerts, this one is Undo.
                    Button(String(localized: "scan.undo", defaultValue: "Annulla", comment: "Takes back the copy just saved."), action: model.undo)
                        .buttonStyle(.bordered)
                        .tint(SbuTheme.ink)
                        .fixedSize()
                        .accessibilityIdentifier("undo")
                }
            }
        }
        .padding(SbuTheme.space4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SbuTheme.paper, in: .rect(cornerRadius: SbuTheme.radiusCard))
        .fixedSize(horizontal: false, vertical: true)
    }

    private var hint: LocalizedStringKey {
        if let last = model.lastSaved, let card = model.library.card(last.cardID) {
            return "Salvata: \(card.name). Avanti con la prossima."
        }
        return switch (model.mode, model.seesCard) {
        case (_, false): "Metti la carta nella cornice, con la riga in basso a fuoco."
        case (.confirm, true): "Tieni ferma la carta."
        case (.burst, true): "Tieni ferma la carta: si salva da sola."
        }
    }
}
