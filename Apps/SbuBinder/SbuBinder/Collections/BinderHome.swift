import SbuKit
import SwiftData
import SwiftUI

/// The tool screen: your collection as a binder, its cards in a grid by set, and Scansiona always
/// under the thumb.
struct BinderHome: View {
    @Environment(Library.self) private var library
    @Environment(\.modelContext) private var context
    @Query private var entries: [CollectionEntry]
    @State private var isScanning = false
    @State private var isSearching = false
    @State private var isExporting = false
    @State private var openedCard: String?
    @State private var openedSet: CardSet?

    var body: some View {
        ScrollView { content }
            .sbuPaper(grid: entries.isEmpty)
            .safeAreaInset(edge: .bottom) { actions }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Cerca una carta", systemImage: "magnifyingglass") { isSearching = true }
                        .accessibilityIdentifier("search")
                }
            }
            .navigationDestination(item: $openedCard) { CardDetailScreen(cardID: $0) }
            .navigationDestination(item: $openedSet) { SetScreen(set: $0) }
            .fullScreenCover(isPresented: $isScanning) {
                ScannerScreen(model: ScanModel(library: library, store: CollectionStore(context: context)))
            }
            .sheet(isPresented: $isSearching) { CatalogSearchSheet() }
            .sheet(isPresented: $isExporting) { ExportScreen() }
    }

    private var content: some View {
        let owned = library.ownedCards(entries)
        let copies = entries.reduce(0) { $0 + $1.quantity }
        return VStack(alignment: .leading, spacing: SbuTheme.space8) {
            VStack(alignment: .leading, spacing: SbuTheme.space6) {
                SbuScreenTitle("La mia collezione", cartiglio: String(localized: "Sbu · Binder · \(library.pack.name)"))
                if owned.isEmpty {
                    SbuEmpty(sentence: "Inquadra la prima carta: Sbu Binder legge la riga in basso e la mette qui.")
                } else {
                    SbuFigure(
                        value: copies.formatted(),
                        context: Text("\(owned.count) carte diverse"),
                        accessibilityLabel: Text("\(copies) copie, \(owned.count) carte diverse")
                    )
                }
            }
            ForEach(OwnedCard.sections(owned, sets: library.sets), id: \.set.code) { section in
                setSection(section.set, cards: section.cards)
            }
        }
        .padding(.horizontal, SbuTheme.space4)
        .padding(.bottom, SbuTheme.space6)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Always under the thumb, over the grid's last row.
    private var actions: some View {
        HStack(spacing: SbuTheme.space3) {
            Button("Scansiona", systemImage: "camera.viewfinder") { isScanning = true }
                .buttonStyle(SbuButtonStyle(.primary))
                .accessibilityIdentifier("scan")
            if !entries.isEmpty {
                Button("Esporta") { isExporting = true }
                    .buttonStyle(SbuButtonStyle(.secondary))
                    .accessibilityIdentifier("export")
            }
        }
        .padding(.horizontal, SbuTheme.space4)
        .padding(.vertical, SbuTheme.space2)
        .background(SbuTheme.paper)
    }

    private func setSection(_ set: CardSet, cards: [OwnedCard]) -> some View {
        // Completion counts the set's own cards only, as its checklist does; promos still show in the grid.
        let held = cards.filter { library.mainCards.contains($0.cardID) }.count
        return VStack(alignment: .leading, spacing: SbuTheme.space3) {
            // The set's name opens its checklist, missing cards included.
            Button { openedSet = set } label: {
                HStack(alignment: .firstTextBaseline) {
                    Text(set.name)
                        .font(.headline)
                    Spacer()
                    Text("\(held.formatted())/\(set.cardCount.formatted())")
                        .font(.subheadline)
                        .monospacedDigit()
                        .foregroundStyle(SbuTheme.inkMuted)
                    Image(systemName: "chevron.right")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(SbuTheme.inkMuted)
                }
                .foregroundStyle(SbuTheme.ink)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("\(set.name): \(held) di \(set.cardCount)"))
            .accessibilityHint(Text("Mostra le carte del set, anche quelle che mancano"))
            .accessibilityAddTraits([.isHeader, .isButton])
            .accessibilityIdentifier("set-\(set.code)")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: SbuTheme.space3), count: 3), spacing: SbuTheme.space3) {
                ForEach(cards) { owned in
                    Button { openedCard = owned.cardID } label: {
                        CardCell(owned: owned, name: library.card(owned.cardID)?.name ?? owned.cardID)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("card-\(owned.cardID)")
                }
            }
        }
    }
}

#Preview("Light") {
    NavigationStack { BinderHome() }
        .modelContainer(.preview)
        .environment(Library())
        .environment(\.sbuAccent, .binder)
}

#Preview("Dark") {
    NavigationStack { BinderHome() }
        .modelContainer(.preview)
        .environment(Library())
        .environment(\.sbuAccent, .binder)
        .preferredColorScheme(.dark)
}
