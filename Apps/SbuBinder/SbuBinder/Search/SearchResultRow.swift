import SbuKit
import SwiftUI

/// One card found by name: what it is, how many the collection already holds, and − / + for the copies
/// in the finish and language picked above.
struct SearchResultRow: View {
    let cardID: String
    let name: String
    let detail: String
    /// The catalog's rarity word, so a card's Enchanted or Epic print is told from the plain one.
    let rarity: String
    /// Copies in the picked finish and language: what − and + change.
    let count: Int
    /// Copies of this card in every finish and language.
    let total: Int
    let add: () -> Void
    let remove: () -> Void

    var body: some View {
        HStack(spacing: SbuTheme.space2) {
            HStack(spacing: SbuTheme.space3) {
                CardThumbnail(cardID: cardID, width: 40)
                VStack(alignment: .leading, spacing: 2) {
                    Text(name)
                    Text(detail)
                        .font(.subheadline)
                        .foregroundStyle(SbuTheme.inkMuted)
                    Text(LocalizedStringKey(rarity))
                        .font(.footnote.weight(.semibold))
                    if total > 0 {
                        Text("Nella collezione: \(total)")
                            .font(.footnote)
                            .foregroundStyle(SbuTheme.inkMuted)
                            .monospacedDigit()
                    }
                }
                Spacer(minLength: SbuTheme.space2)
            }
            .accessibilityElement(children: .combine)
            if count > 0 {
                iconButton(Text("Togli una copia di \(name)"), symbol: "minus.circle", action: remove)
                Text(count.formatted())
                    .font(.headline)
                    .monospacedDigit()
                    .accessibilityHidden(true)
            }
            iconButton(Text("Aggiungi una copia di \(name)"), symbol: "plus.circle", action: add)
                .accessibilityValue(Text("\(count) copie"))
        }
    }

    /// Icon only, a finger wide, and borderless so a tap hits the button and not the row.
    private func iconButton(_ title: Text, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label { title } icon: { Image(systemName: symbol) }
        }
        .labelStyle(.iconOnly)
        .font(.title3.weight(.medium))
        .frame(minWidth: SbuTheme.controlRoundSm, minHeight: SbuTheme.controlRoundSm)
        .contentShape(.rect)
        .buttonStyle(.borderless)
        .tint(SbuTheme.ink)
    }
}

#Preview("Light") {
    List {
        SearchResultRow(cardID: "1", name: "Ariel", detail: "Sirena curiosa · Il primo capitolo 1", rarity: "Enchanted", count: 2, total: 3, add: {}, remove: {})
        SearchResultRow(cardID: "2", name: "Stitch", detail: "Sperimentatore · Il primo capitolo 23", rarity: "Common", count: 0, total: 0, add: {}, remove: {})
    }
    .environment(Library())
}

#Preview("Dark") {
    List {
        SearchResultRow(cardID: "1", name: "Ariel", detail: "Sirena curiosa · Il primo capitolo 1", rarity: "Enchanted", count: 2, total: 3, add: {}, remove: {})
    }
    .environment(Library())
    .preferredColorScheme(.dark)
}
