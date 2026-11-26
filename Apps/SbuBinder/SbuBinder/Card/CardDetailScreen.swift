import SbuKit
import SwiftData
import SwiftUI

/// One card: its picture, what it is, and how many copies the collection holds, by finish and language.
struct CardDetailScreen: View {
    let cardID: String
    let collection: CardCollection
    @Environment(Library.self) private var library
    @Environment(\.modelContext) private var context
    @State private var newFinish = ""
    @State private var newLanguage = ""

    private var store: CollectionStore { CollectionStore(context: context) }

    private var copies: [CollectionEntry] {
        (collection.entries ?? [])
            .filter { $0.game == library.pack.id && $0.cardID == cardID }
            .sorted { ($0.finish, $0.language) < ($1.finish, $1.language) }
    }

    var body: some View {
        let card = library.card(cardID)
        List {
            Section {
                HStack(alignment: .top, spacing: SbuTheme.space4) {
                    CardThumbnail(cardID: cardID, width: 140, accessibilityName: card?.name)
                    VStack(alignment: .leading, spacing: SbuTheme.space2) {
                        Text(card?.name ?? cardID)
                            .font(.title2.bold())
                        if let version = card?.version {
                            Text(version)
                                .font(.headline)
                                .foregroundStyle(SbuTheme.inkMuted)
                        }
                    }
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }
            Section {
                if let card {
                    LabeledContent("Set", value: library.setName(card.setCode))
                    LabeledContent("Riga sulla carta", value: card.printedLine)
                    LabeledContent("Rarità") { Text(LocalizedStringKey(card.rarity)) }
                    LabeledContent("Illustrazione", value: card.artists)
                }
            }
            Section {
                ForEach(copies) { entry in
                    Stepper(value: quantity(of: entry), in: 0...999) {
                        VStack(alignment: .leading) {
                            Text("\(entry.quantity) × \(finishName(entry.finish))")
                            Text(LanguageName.of(entry.language))
                                .font(.subheadline)
                                .foregroundStyle(SbuTheme.inkMuted)
                        }
                    }
                }
                Picker("Finitura", selection: $newFinish) {
                    ForEach(library.pack.finishes) { Text($0.label).tag($0.id) }
                }
                Picker("Lingua", selection: $newLanguage) {
                    ForEach(library.pack.languages, id: \.self) { Text(LanguageName.of($0)).tag($0) }
                }
                Button("Aggiungi una copia", systemImage: "plus") {
                    store.add(CopyKey(game: library.pack.id, cardID: cardID, language: newLanguage, finish: newFinish), to: collection)
                }
                .sbuHaptic(.dot, trigger: copies.reduce(0) { $0 + $1.quantity })
            } header: {
                Text("Nella collezione")
                    .accessibilityIdentifier("inCollection")
            }
            Section {
                Text(UnofficialNotice.text)
                    .font(.footnote)
                    .foregroundStyle(SbuTheme.inkMuted)
            }
        }
        .navigationTitle(card?.name ?? "")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if newFinish.isEmpty { newFinish = library.pack.finishes.first?.id ?? "" }
            if newLanguage.isEmpty { newLanguage = copies.first?.language ?? library.defaultLanguage }
        }
    }

    private func quantity(of entry: CollectionEntry) -> Binding<Int> {
        Binding { entry.quantity } set: { store.setQuantity($0, of: entry) }
    }

    private func finishName(_ id: String) -> String {
        library.pack.finishes.first { $0.id == id }.map { String(localized: $0.label) } ?? id
    }
}

#Preview("Light") {
    NavigationStack {
        CardDetailScreen(cardID: "1", collection: .preview)
    }
    .modelContainer(.preview)
    .environment(Library())
}

#Preview("Dark") {
    NavigationStack {
        CardDetailScreen(cardID: "1", collection: .preview)
    }
    .modelContainer(.preview)
    .environment(Library())
    .preferredColorScheme(.dark)
}
