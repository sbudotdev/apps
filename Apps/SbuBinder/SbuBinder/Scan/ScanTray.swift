import SbuKit
import SwiftData
import SwiftUI

/// The bottom of the scanner between cards: the session's counter, which opens the list of what it
/// saved, and the copy just saved with Foil and "Annulla"; before the first, what to do.
struct ScanTray: View {
    @Bindable var model: ScanModel
    @State private var isListOpen = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space3) {
            counter
            if let last = model.lastSaved {
                LastSavedRow(model: model, copy: last)
            } else {
                Text(hint)
                    .font(.subheadline)
                    .foregroundStyle(SbuTheme.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if isListOpen && model.savedCount > 0 {
                list
                    .transition(SbuMotion.transition(from: .bottom, reduceMotion: reduceMotion))
            }
        }
        .padding(SbuTheme.space4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SbuTheme.paper, in: .rect(cornerRadius: SbuTheme.radiusCard))
        .fixedSize(horizontal: false, vertical: true)
        .animation(SbuMotion.animation(SbuMotion.short, reduceMotion: reduceMotion), value: isListOpen)
    }

    /// "3 salvate": opens and closes the session's list.
    private var counter: some View {
        Button { isListOpen.toggle() } label: {
            HStack(alignment: .firstTextBaseline, spacing: SbuTheme.space1) {
                Text("\(model.savedCount) salvate")
                    .font(.title3.weight(.semibold))
                    .monospacedDigit()
                SbuFullStop(model.savedCount > 0 ? .set : .waiting, size: .mark)
                if model.savedCount > 0 {
                    Image(systemName: isListOpen ? "chevron.down" : "chevron.up")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(SbuTheme.inkMuted)
                        .padding(.leading, SbuTheme.space1)
                }
            }
            .foregroundStyle(SbuTheme.ink)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(model.savedCount == 0)
        .fixedSize()
        .accessibilityLabel(Text("\(model.savedCount) salvate in questa sessione"))
        .accessibilityHint(model.savedCount == 0 ? Text(verbatim: "") : isListOpen ? Text("Nasconde l'elenco") : Text("Mostra l'elenco"))
        .accessibilityIdentifier("sessionCount")
    }

    private var list: some View {
        ScrollView {
            LazyVStack(spacing: SbuTheme.space1) {
                ForEach(model.log.rows) { row in
                    SessionRow(row: row, name: model.library.card(row.copy.cardID)?.name ?? row.copy.cardID,
                               isFoil: model.isFoil(row.copy.finish)) {
                        model.removeOne(row.copy)
                    }
                }
            }
        }
        // Eight grid cells: about five rows, the camera stays in view above.
        .frame(maxHeight: SbuTheme.gridCell * 8)
        .scrollBounceBehavior(.basedOnSize)
    }

    private var hint: LocalizedStringKey {
        switch (model.mode, model.seesCard) {
        case (_, false): "Metti la carta nella cornice, con la riga in basso a fuoco."
        case (.confirm, true): "Tieni ferma la carta."
        case (.burst, true): "Tieni ferma la carta: si salva da sola."
        }
    }
}

#Preview("Light") {
    ScanTray(model: ScanModel(library: Library(), collection: .preview, store: CollectionStore(context: ModelContainer.preview.mainContext), isDemo: true))
        .padding()
        .background(Color.gray)
        .environment(Library())
}

#Preview("Dark") {
    ScanTray(model: ScanModel(library: Library(), collection: .preview, store: CollectionStore(context: ModelContainer.preview.mainContext), isDemo: true))
        .padding()
        .background(Color.gray)
        .environment(Library())
        .preferredColorScheme(.dark)
}
