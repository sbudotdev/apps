import SbuKit
import SwiftData
import SwiftUI

/// The copy just saved: which card, in which language and finish, with Foil to fix the finish after the
/// fact and "Annulla" to take it back.
struct LastSavedRow: View {
    @Bindable var model: ScanModel
    let copy: CopyKey

    var body: some View {
        let card = model.library.card(copy.cardID)
        HStack(alignment: .top, spacing: SbuTheme.space3) {
            CardThumbnail(cardID: copy.cardID, width: 40)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: SbuTheme.space2) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(card?.name ?? copy.cardID)
                        .font(.subheadline.weight(.semibold))
                    Text(LanguageName.of(copy.language))
                        .font(.footnote)
                        .foregroundStyle(SbuTheme.inkMuted)
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("Salvata: \(card?.name ?? copy.cardID), \(LanguageName.of(copy.language))"))
                HStack(spacing: SbuTheme.space2) {
                    if model.library.offersFinishChoice(among: [copy.cardID]) {
                        Toggle("Foil", isOn: isFoil)
                            .toggleStyle(.button)
                            .fixedSize()
                            .accessibilityIdentifier("lastFoil")
                    } else if model.isFoil(copy.finish) {
                        Text("Foil")
                            .font(.subheadline)
                            .foregroundStyle(SbuTheme.inkMuted)
                    }
                    // Its own key: "Annulla" alone is Cancel in the alerts, this one is Undo.
                    Button(String(localized: "scan.undo", defaultValue: "Annulla", comment: "Takes back the copy just saved."), action: model.undo)
                        .fixedSize()
                        .accessibilityIdentifier("undo")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.bordered)
        .tint(SbuTheme.ink)
    }

    private var isFoil: Binding<Bool> {
        Binding { model.isFoil(copy.finish) } set: { _ in model.switchLastFinish() }
    }
}

#Preview("Light") {
    LastSavedRow(model: ScanModel(library: Library(), store: CollectionStore(context: ModelContainer.preview.mainContext), isDemo: true),
                 copy: CopyKey(game: "lorcana", cardID: "1", language: "it", finish: "foil"))
        .padding()
        .environment(Library())
}

#Preview("Dark") {
    LastSavedRow(model: ScanModel(library: Library(), store: CollectionStore(context: ModelContainer.preview.mainContext), isDemo: true),
                 copy: CopyKey(game: "lorcana", cardID: "1", language: "en", finish: "normal"))
        .padding()
        .environment(Library())
        .preferredColorScheme(.dark)
}
