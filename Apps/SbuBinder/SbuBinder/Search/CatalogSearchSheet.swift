import SbuKit
import SwiftUI

/// Adds a card by name, for the ones the camera cannot read: each tap adds one copy in the chosen
/// finish and language.
struct CatalogSearchSheet: View {
    let collection: CardCollection
    @Environment(Library.self) private var library
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var results: [CatalogCard] = []
    @State private var finish = ""
    @State private var language = ""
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
                        Button { add(card) } label: {
                            HStack(spacing: SbuTheme.space3) {
                                CardThumbnail(cardID: card.id, width: 40)
                                VStack(alignment: .leading) {
                                    Text(card.name)
                                    Text([card.version, "\(library.setName(card.setCode)) \(card.number)"].compactMap { $0 }.joined(separator: " · "))
                                        .font(.subheadline)
                                        .foregroundStyle(SbuTheme.inkMuted)
                                }
                                Spacer()
                                Image(systemName: "plus.circle")
                                    .accessibilityHidden(true)
                            }
                        }
                        .tint(SbuTheme.ink)
                        .accessibilityHint(Text("Aggiunge una copia"))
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

    private func add(_ card: CatalogCard) {
        CollectionStore(context: context).add(CopyKey(game: library.pack.id, cardID: card.id, language: language, finish: finish), to: collection)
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
