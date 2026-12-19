import SbuKit
import SwiftData
import SwiftUI

/// One card: its picture large, what it is, and how many copies the collection holds. Copies are counted
/// per finish in one language at a time, picked on a row of pills that shows the copies in each.
struct CardDetailScreen: View {
    let cardID: String
    @Query private var held: [CollectionEntry]
    @Environment(Library.self) private var library
    @Environment(\.modelContext) private var context
    /// The language picked on the pills; until then the one held most, or the app's.
    @State private var chosenLanguage: String?

    init(cardID: String) {
        self.cardID = cardID
        _held = Query(filter: #Predicate<CollectionEntry> { $0.cardID == cardID })
    }

    private var language: String {
        chosenLanguage ?? copies.max { $0.quantity < $1.quantity }?.language ?? library.defaultLanguage
    }

    private var store: CollectionStore { CollectionStore(context: context) }

    private var copies: [CollectionEntry] {
        held.filter { $0.game == library.pack.id }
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
                languages
                ForEach(library.pack.finishes.filter { library.finishIDs(of: cardID).contains($0.id) }) { finish in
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
    }

    /// One pill per language, with the copies held in it: tapping one shows its finishes.
    private var languages: some View {
        ScrollView(.horizontal) {
            HStack(spacing: SbuTheme.space2) {
                ForEach(library.pack.languages, id: \.self) { code in
                    let count = copies(in: code)
                    let label = count > 0 ? "\(code.uppercased()) \(count.formatted())" : code.uppercased()
                    if code == language {
                        Button(label) {}
                            .buttonStyle(.borderedProminent)
                            .accessibilityLabel(LanguageName.of(code))
                            .accessibilityValue(Text("\(count) copie"))
                            .accessibilityAddTraits(.isSelected)
                    } else {
                        Button(label) { chosenLanguage = code }
                            .buttonStyle(.bordered)
                            .accessibilityLabel(LanguageName.of(code))
                            .accessibilityValue(Text("\(count) copie"))
                    }
                }
            }
            .monospacedDigit()
            .tint(SbuTheme.ink)
        }
        .scrollIndicators(.hidden)
        .accessibilityIdentifier("languages")
    }

    private func copies(in code: String) -> Int {
        copies.filter { $0.language == code }.reduce(0) { $0 + $1.quantity }
    }

    private func quantity(finish: String) -> Int {
        copies.first { $0.finish == finish && $0.language == language }?.quantity ?? 0
    }

    private func setQuantity(_ value: Int, finish: String) {
        // Stay on this language even when its last copy goes.
        chosenLanguage = language
        if let entry = copies.first(where: { $0.finish == finish && $0.language == language }) {
            store.setQuantity(value, of: entry)
        } else if value > 0 {
            store.add(CopyKey(game: library.pack.id, cardID: cardID, language: language, finish: finish), quantity: value)
        }
    }
}

#Preview("Light") {
    NavigationStack {
        CardDetailScreen(cardID: "1")
    }
    .modelContainer(.preview)
    .environment(Library())
}

#Preview("Dark") {
    NavigationStack {
        CardDetailScreen(cardID: "1")
    }
    .modelContainer(.preview)
    .environment(Library())
    .preferredColorScheme(.dark)
}
