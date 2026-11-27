import SbuKit
import SwiftData
import SwiftUI

/// The tool screen: the open collection as a binder, its cards in a grid by set, and Scansiona always
/// under the thumb. The title switches, creates, renames and deletes collections.
struct BinderHome: View {
    @Environment(Library.self) private var library
    @Environment(\.modelContext) private var context
    @Query(sort: \CardCollection.createdAt) private var collections: [CardCollection]
    /// The open collection, by creation time: names can repeat.
    @AppStorage("openCollection") private var openKey: Double = 0
    @State private var isScanning = false
    @State private var isSearching = false
    @State private var naming: Naming?
    @State private var name = ""
    @State private var isConfirmingDelete = false
    @State private var openedCard: String?
    @State private var openedSet: CardSet?

    private enum Naming: Identifiable {
        case new, rename
        var id: Self { self }
    }

    private var collection: CardCollection? {
        collections.first { $0.createdAt.timeIntervalSince1970 == openKey } ?? collections.first
    }

    var body: some View {
        ScrollView {
            if let collection {
                content(collection)
            }
        }
        .sbuPaper(grid: (collection?.entries ?? []).isEmpty)
        .safeAreaInset(edge: .bottom) { scanButton }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Cerca una carta", systemImage: "magnifyingglass") { isSearching = true }
                    .accessibilityIdentifier("search")
            }
        }
        .navigationDestination(item: $openedCard) { id in
            if let collection { CardDetailScreen(cardID: id, collection: collection) }
        }
        .navigationDestination(item: $openedSet) { set in
            if let collection { SetScreen(set: set, collection: collection) }
        }
        .fullScreenCover(isPresented: $isScanning) {
            if let collection {
                ScannerScreen(model: ScanModel(library: library, collection: collection, store: CollectionStore(context: context)))
            }
        }
        .sheet(isPresented: $isSearching) {
            if let collection { CatalogSearchSheet(collection: collection) }
        }
        .alert(naming == .rename ? "Rinomina" : "Nuova collezione", isPresented: isNaming) {
            TextField("Nome", text: $name)
            Button("Annulla", role: .cancel) {}
            Button(naming == .rename ? "Salva" : "Crea", action: saveName)
        }
        .confirmationDialog("Eliminare \(collection?.name ?? "")?", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button("Elimina la collezione", role: .destructive, action: deleteOpen)
        } message: {
            Text("Le carte salvate qui vengono cancellate da questo iPhone.")
        }
        .onAppear(perform: ensureCollection)
    }

    private var isNaming: Binding<Bool> {
        Binding { naming != nil } set: { if !$0 { naming = nil } }
    }

    private func content(_ collection: CardCollection) -> some View {
        let owned = library.ownedCards(in: collection)
        return VStack(alignment: .leading, spacing: SbuTheme.space8) {
            VStack(alignment: .leading, spacing: SbuTheme.space6) {
                switcher(collection)
                if owned.isEmpty {
                    SbuEmpty(sentence: "Inquadra la prima carta: Sbu Binder legge la riga in basso e la mette qui.")
                } else {
                    SbuFigure(
                        value: collection.copyCount.formatted(),
                        context: Text("\(owned.count) carte diverse"),
                        accessibilityLabel: Text("\(collection.copyCount) copie, \(owned.count) carte diverse")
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

    /// The collection's name as the screen title, opening the collections menu.
    private func switcher(_ collection: CardCollection) -> some View {
        Menu {
            Picker("Collezione", selection: $openKey) {
                ForEach(collections) { item in
                    Text(item.name).tag(item.createdAt.timeIntervalSince1970)
                }
            }
            Divider()
            Button("Nuova collezione", systemImage: "plus") {
                name = ""
                naming = .new
            }
            Button("Rinomina", systemImage: "pencil") {
                name = collection.name
                naming = .rename
            }
            Button("Elimina la collezione", systemImage: "trash", role: .destructive) { isConfirmingDelete = true }
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: SbuTheme.space2) {
                SbuScreenTitle(verbatim: collection.name, cartiglio: String(localized: "Sbu · Binder · \(library.pack.name)"))
                Image(systemName: "chevron.down")
                    .font(.headline.weight(.medium))
                    .foregroundStyle(SbuTheme.inkMuted)
                    .accessibilityHidden(true)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Collezione: \(collection.name)"))
        .accessibilityHint(Text("Cambia, crea, rinomina o elimina una collezione"))
        .accessibilityIdentifier("collectionMenu")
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

    /// Always under the thumb, over the grid's last row.
    private var scanButton: some View {
        Button("Scansiona", systemImage: "camera.viewfinder") { isScanning = true }
            .buttonStyle(SbuButtonStyle(.primary))
            .accessibilityIdentifier("scan")
            .padding(.horizontal, SbuTheme.space4)
            .padding(.vertical, SbuTheme.space2)
            .background(SbuTheme.paper)
            .disabled(collection == nil)
    }

    /// The binder always has a collection open: the first launch makes one, so the first tap can scan.
    private func ensureCollection() {
        guard collections.isEmpty else { return }
        let first = CardCollection(name: String(localized: "La mia collezione"))
        context.insert(first)
        try? context.save()
        openKey = first.createdAt.timeIntervalSince1970
    }

    private func saveName() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        switch naming {
        case .new:
            let new = CardCollection(name: trimmed.isEmpty ? String(localized: "Collezione") : trimmed)
            context.insert(new)
            openKey = new.createdAt.timeIntervalSince1970
        case .rename:
            if !trimmed.isEmpty { collection?.name = trimmed }
        case nil:
            break
        }
        try? context.save()
        naming = nil
    }

    private func deleteOpen() {
        guard let collection else { return }
        let wasLast = collections.count == 1
        CollectionStore(context: context).delete(collection)
        openKey = 0
        // @Query has not caught up yet: the last collection gone, make the next one now.
        if wasLast {
            let first = CardCollection(name: String(localized: "La mia collezione"))
            context.insert(first)
            try? context.save()
            openKey = first.createdAt.timeIntervalSince1970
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
