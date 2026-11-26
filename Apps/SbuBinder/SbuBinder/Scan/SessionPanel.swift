import SbuKit
import SwiftUI

/// The bottom of the scanner between cards: the copies saved in this session, the finish they get,
/// and, after a save, what was saved with "Annulla".
struct SessionPanel: View {
    @Bindable var model: ScanModel
    let finish: (String) -> String

    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space3) {
            if let last = model.lastSaved, let card = model.library.card(last.cardID) {
                HStack(spacing: SbuTheme.space3) {
                    CardThumbnail(cardID: card.id, width: 36)
                    VStack(alignment: .leading) {
                        Text("Salvata: \(card.name)")
                            .font(.subheadline.weight(.semibold))
                        Text("\(finish(last.finish)) · \(LanguageName.of(last.language))")
                            .font(.footnote)
                            .foregroundStyle(SbuTheme.inkMuted)
                    }
                }
                .accessibilityElement(children: .combine)
            }
            // Not an SbuFigure: here the camera is the content, and a 144 pt figure would cover the card.
            HStack(alignment: .firstTextBaseline, spacing: SbuTheme.space2) {
                HStack(alignment: .firstTextBaseline, spacing: SbuTheme.space2) {
                    Text("\(model.savedCount) salvate")
                        .font(.title2.weight(.semibold))
                        .monospacedDigit()
                    SbuFullStop(model.savedCount > 0 ? .set : .waiting, size: .inline)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("\(model.savedCount) salvate in questa sessione"))
                .accessibilityIdentifier("sessionCount")
                Spacer()
                if model.lastSaved != nil {
                    // Its own key: "Annulla" alone is Cancel in the alerts, this one is Undo.
                    Button(String(localized: "scan.undo", defaultValue: "Annulla", comment: "Takes back the copy just saved."), action: model.undo)
                        .buttonStyle(.bordered)
                }
            }
            Text(hint)
                .font(.subheadline)
                .foregroundStyle(SbuTheme.inkMuted)
            Toggle("Foil", isOn: isFoil)
                .toggleStyle(SbuToggleStyle())
        }
        // Its own height whatever the camera above: the bottom panel never squeezes its text.
        .fixedSize(horizontal: false, vertical: true)
        .padding(SbuTheme.space4)
        .background(SbuTheme.paper, in: .rect(cornerRadius: SbuTheme.radiusCard))
    }

    private var hint: LocalizedStringKey {
        switch (model.mode, model.seesCard) {
        case (_, false): "Inquadra una carta intera, con la riga in basso a fuoco."
        case (.confirm, true): "Tieni ferma la carta."
        case (.burst, true): "Tieni ferma la carta: si salva da sola."
        }
    }

    /// Foil is the pack's second finish when it has one: the toggle flips between the first two.
    private var isFoil: Binding<Bool> {
        let finishes = model.library.pack.finishes.map(\.id)
        return Binding {
            finishes.count > 1 && model.finish == finishes[1]
        } set: { isOn in
            if let id = isOn ? finishes.dropFirst().first : finishes.first { model.finish = id }
        }
    }
}
