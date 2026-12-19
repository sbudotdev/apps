import SbuKit
import SwiftData
import SwiftUI

/// A set's checklist: every card of the set by number, the ones held in full and the missing ones
/// faded, to see at a glance what is left to complete it; the promos filed under the set follow apart.
/// A card opens its page, where copies are added.
struct SetScreen: View {
    let set: CardSet
    @Environment(Library.self) private var library
    @Query private var entries: [CollectionEntry]
    @State private var filter = Filter.all

    init(set: CardSet) {
        self.set = set
    }

    enum Filter: Hashable, CaseIterable {
        case all, missing, owned

        var label: LocalizedStringKey {
            switch self {
            case .all: "Tutte"
            case .missing: "Mancanti"
            case .owned: "Possedute"
            }
        }
    }

    var body: some View {
        let cards = library.catalog?.cards(inSet: set.code) ?? []
        let owned = Dictionary(uniqueKeysWithValues: library.ownedCards(entries).filter { $0.setCode == set.code }.map { ($0.cardID, $0) })
        let shown = cards.filter {
            switch filter {
            case .all: true
            case .missing: owned[$0.id] == nil
            case .owned: owned[$0.id] != nil
            }
        }
        let main = shown.filter { library.mainCards.contains($0.id) }
        let promos = shown.filter { !library.mainCards.contains($0.id) }
        let held = owned.keys.filter { library.mainCards.contains($0) }.count
        ScrollView {
            VStack(alignment: .leading, spacing: SbuTheme.space4) {
                Text("\(held) di \(set.cardCount)")
                    .font(.title3.weight(.semibold))
                    .monospacedDigit()
                Picker("Mostra", selection: $filter) {
                    ForEach(Filter.allCases, id: \.self) { Text($0.label).tag($0) }
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("setFilter")
                if main.isEmpty {
                    Text(filter == .missing ? "Hai tutte le carte di questo set." : "Nessuna carta di questo set.")
                        .foregroundStyle(SbuTheme.inkMuted)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, SbuTheme.space4)
                }
                grid(main, owned: owned)
                if !promos.isEmpty {
                    Text("Promo")
                        .font(.headline)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, SbuTheme.space4)
                    grid(promos, owned: owned)
                }
            }
            .padding(.horizontal, SbuTheme.space4)
            .padding(.bottom, SbuTheme.space6)
        }
        .background(SbuTheme.paper)
        .navigationTitle(set.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func grid(_ cards: [CatalogCard], owned: [String: OwnedCard]) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: SbuTheme.space3), count: 3), spacing: SbuTheme.space4) {
            ForEach(cards) { card in
                // A link, not a second navigationDestination for String: the binder already has one.
                NavigationLink {
                    CardDetailScreen(cardID: card.id)
                } label: {
                    cell(card, owned: owned[card.id])
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("set-card-\(card.id)")
            }
        }
    }

    /// A held card as the binder shows it; a missing one faded, so the gaps stand out.
    private func cell(_ card: CatalogCard, owned: OwnedCard?) -> some View {
        VStack(spacing: SbuTheme.space1) {
            if let owned {
                CardCell(owned: owned, name: card.name)
            } else {
                CardThumbnail(cardID: card.id, width: 104)
                    .frame(maxWidth: .infinity)
                    .saturation(0)
                    // shortcut: no dimming token in Design/tokens.json yet, add one if a second screen needs it.
                    .opacity(0.35)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text("\(card.name), manca"))
            }
            Text(verbatim: "#\(card.number.formatted())")
                .font(.caption)
                .monospacedDigit()
                .foregroundStyle(SbuTheme.inkMuted)
                .accessibilityHidden(true)
        }
    }
}

#Preview("Light") {
    NavigationStack {
        SetScreen(set: CardSet(code: "1", name: "Capitolo Primo", cardCount: 216))
    }
    .modelContainer(.preview)
    .environment(Library())
}

#Preview("Dark") {
    NavigationStack {
        SetScreen(set: CardSet(code: "1", name: "Capitolo Primo", cardCount: 216))
    }
    .modelContainer(.preview)
    .environment(Library())
    .preferredColorScheme(.dark)
}
