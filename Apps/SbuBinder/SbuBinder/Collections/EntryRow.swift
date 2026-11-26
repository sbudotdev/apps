import SbuKit
import SwiftUI

/// A card in a collection: picture, name, where it comes from, finish, language and how many.
struct EntryRow: View {
    let entry: CollectionEntry
    @Environment(Library.self) private var library

    var body: some View {
        let card = library.card(entry.cardID)
        HStack(spacing: SbuTheme.space3) {
            CardThumbnail(cardID: entry.cardID, width: 40)
            VStack(alignment: .leading, spacing: SbuTheme.space1) {
                Text(card?.name ?? entry.cardID)
                Text(details(card))
                    .font(.subheadline)
                    .foregroundStyle(SbuTheme.inkMuted)
            }
            Spacer()
            Text("× \(entry.quantity.formatted())")
                .monospacedDigit()
        }
        // The whole row takes the tap, the gap before the count included.
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }

    private func details(_ card: CatalogCard?) -> String {
        let finish = library.pack.finishes.first { $0.id == entry.finish }.map { String(localized: $0.label) } ?? entry.finish
        let place = card.map { "\(library.setName($0.setCode)) \($0.number)" } ?? ""
        return [place, finish, LanguageName.of(entry.language)].filter { !$0.isEmpty }.joined(separator: " · ")
    }
}
