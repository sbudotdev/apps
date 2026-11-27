import SbuKit
import SwiftUI

/// Adds a card by name, for the ones the camera cannot read: each row shows the copies held and adds or
/// takes one in the chosen finish and language.
struct CatalogSearchSheet: View {
    let collection: CardCollection
    @Environment(Library.self) private var library
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var results: [CatalogCard] = []
    /// Kept between visits: cards added by hand usually come in batches of one finish and language.
    @AppStorage("searchFinish") private var finish = ""
    @AppStorage("searchLanguage") private var language = ""
    @State private var added = 0

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Finitura", selection: $finish) {
                        ForEach(library.pack.finishes) { Text($0.label).tag($0.id) }
                    }
                    Picker("Lingua", selection: $language) {
                        ForEach(library.pack.languages, id: \.self) { Text(LanguageName.of($0)).tag($0) }
                    }
                }
                Section {
                    ForEach(results) { card in
                        SearchResultRow(
                            cardID: card.id,
                            name: card.name,
                            detail: [card.version, "\(library.setName(card.setCode)) · #\(card.number.formatted())"].compactMap { $0 }.joined(separator: " · "),
                            rarity: card.rarity,
                            count: store.entry(copy(card), in: collection)?.quantity ?? 0,
                            total: (collection.entries ?? []).filter { $0.game == library.pack.id && $0.cardID == card.id }.reduce(0) { $0 + $1.quantity },
                            add: { add(card) },
                            remove: { remove(card) }
                        )
                    }
                } footer: {
                    if !query.isEmpty && results.isEmpty {
                        Text("Nessuna carta con questo nome.")
                    }
                }
            }
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: Text("Nome della carta"))
            .navigationTitle("Cerca una carta")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fine") { dismiss() }
                }
            }
            .task(id: query) {
                results = library.catalog?.search(query) ?? []
            }
            .onAppear {
                if finish.isEmpty { finish = library.pack.finishes.first?.id ?? "" }
                if language.isEmpty { language = library.defaultLanguage }
            }
            .sbuHaptic(.dot, trigger: added)
        }
    }

    private var store: CollectionStore { CollectionStore(context: context) }

    private func copy(_ card: CatalogCard) -> CopyKey {
        CopyKey(game: library.pack.id, cardID: card.id, language: language, finish: finish)
    }

    private func add(_ card: CatalogCard) {
        store.add(copy(card), to: collection)
        added += 1
    }

    private func remove(_ card: CatalogCard) {
        guard let entry = store.entry(copy(card), in: collection) else { return }
        store.remove(oneOf: entry)
        added += 1
    }
}

#Preview("Light") {
    CatalogSearchSheet(collection: .preview)
        .modelContainer(.preview)
        .environment(Library())
}

#Preview("Dark") {
    CatalogSearchSheet(collection: .preview)
        .modelContainer(.preview)
        .environment(Library())
        .preferredColorScheme(.dark)
}
