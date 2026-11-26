import SbuKit
import SwiftData
import SwiftUI

/// One card: its picture large, what it is, and how many copies the collection holds. Copies are counted
/// per finish in one language at a time; the other languages held are listed under.
struct CardDetailScreen: View {
    let cardID: String
    let collection: CardCollection
    @Environment(Library.self) private var library
    @Environment(\.modelContext) private var context
    @State private var language = ""

    private var store: CollectionStore { CollectionStore(context: context) }

    private var copies: [CollectionEntry] {
        (collection.entries ?? []).filter { $0.game == library.pack.id && $0.cardID == cardID }
    }

    var body: some View {
        let card = library.card(cardID)
        List {
            Section {
                VStack(spacing: SbuTheme.space4) {
                    CardThumbnail(cardID: cardID, width: 220, accessibilityName: card?.name)
                    VStack(spacing: SbuTheme.space1) {
                        Text(card?.name ?? cardID)
                            .font(.title2.bold())
                        if let version = card?.version {
                            Text(version)
                                .font(.headline)
                                .foregroundStyle(SbuTheme.inkMuted)
                        }
                    }
                    .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }
            Section {
                Picker("Lingua", selection: $language) {
                    ForEach(library.pack.languages, id: \.self) { Text(LanguageName.of($0)).tag($0) }
                }
                ForEach(library.pack.finishes) { finish in
                    let count = quantity(finish: finish.id)
                    Stepper(value: Binding { count } set: { setQuantity($0, finish: finish.id) }, in: 0...999) {
                        LabeledContent {
                            Text(count.formatted())
                                .monospacedDigit()
                                .foregroundStyle(count > 0 ? SbuTheme.ink : SbuTheme.inkMuted)
                        } label: {
                            Text(finish.label)
                        }
                    }
                    .sbuHaptic(.tick, trigger: count)
                    .accessibilityIdentifier("stepper-\(finish.id)")
                }
                ForEach(otherLanguages, id: \.self) { other in
                    Button { language = other } label: {
                        LabeledContent(LanguageName.of(other)) {
                            Text("\(copies.filter { $0.language == other }.reduce(0) { $0 + $1.quantity }) copie")
                        }
                    }
                    .tint(SbuTheme.ink)
                }
            } header: {
                Text("Nella collezione")
                    .accessibilityIdentifier("inCollection")
            }
            Section {
                if let card {
                    LabeledContent("Set", value: library.setName(card.setCode))
                    LabeledContent("Riga sulla carta", value: card.printedLine)
                    LabeledContent("Rarità") { Text(LocalizedStringKey(card.rarity)) }
                    LabeledContent("Illustrazione", value: card.artists)
                }
            } footer: {
                Text(UnofficialNotice.text)
            }
        }
        .scrollContentBackground(.hidden)
        .background(SbuTheme.paper)
        .navigationTitle(card?.name ?? "")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if language.isEmpty {
                language = copies.max { $0.quantity < $1.quantity }?.language ?? library.defaultLanguage
            }
        }
    }

    /// Languages other than the one shown that the collection holds copies in.
    private var otherLanguages: [String] {
        Array(Set(copies.map(\.language))).filter { $0 != language }.sorted()
    }

    private func quantity(finish: String) -> Int {
        copies.first { $0.finish == finish && $0.language == language }?.quantity ?? 0
    }

    private func setQuantity(_ value: Int, finish: String) {
        if let entry = copies.first(where: { $0.finish == finish && $0.language == language }) {
            store.setQuantity(value, of: entry)
        } else if value > 0 {
            let entry = store.add(CopyKey(game: library.pack.id, cardID: cardID, language: language, finish: finish), to: collection)
            if value > 1 { store.setQuantity(value, of: entry) }
        }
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
