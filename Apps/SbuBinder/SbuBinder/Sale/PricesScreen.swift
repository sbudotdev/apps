import SbuKit
import SwiftUI

/// Second step: a price for each rarity that is going out.
struct PricesScreen: View {
    let holdings: [Holding]
    let close: () -> Void
    @Environment(Library.self) private var library
    @State private var texts = RarityPrices.load()
    @FocusState private var focused: String?

    var body: some View {
        let draft = draft
        let counts = copiesByRarity
        let foils = RarityPrices.foilCopies(in: holdings, plainFinish: library.pack.finishes.first?.id ?? "") { library.card($0)?.rarity }
        List {
            Section {
                ForEach(RarityPrices.rarities.filter { counts[$0] != nil }, id: \.self) { rarity in
                    HStack(spacing: SbuTheme.space3) {
                        VStack(alignment: .leading) {
                            Text(LocalizedStringKey(rarity))
                            Text("\(counts[rarity] ?? 0) copie")
                                .font(.subheadline)
                                .foregroundStyle(SbuTheme.inkMuted)
                        }
                        Spacer()
                        TextField(LocalizedStringKey(rarity), text: text(rarity), prompt: Text(verbatim: "0,00"))
                            .keyboardType(.decimalPad)
                            .focused($focused, equals: rarity)
                            .multilineTextAlignment(.trailing)
                            .monospacedDigit()
                            .accessibilityIdentifier("price-\(rarity)")
                        Text(verbatim: "€")
                    }
                }
            } header: {
                Text("Prezzo di una copia")
            } footer: {
                VStack(alignment: .leading, spacing: SbuTheme.space2) {
                    if foils > 0 {
                        Text("Il prezzo vale anche per le foil: \(foils) copie.")
                            .accessibilityIdentifier("foilsIncluded")
                    }
                    if draft.copiesWithoutPrice > 0 {
                        Text("\(draft.copiesWithoutPrice) copie senza prezzo: restano fuori dai file.")
                            .accessibilityIdentifier("withoutPrice")
                    }
                    if draft.unknownCopies > 0 {
                        Text("\(draft.unknownCopies) copie non più nel catalogo: restano fuori dai file.")
                    }
                }
            }
        }
        .scrollDismissesKeyboard(.immediately)
        .scrollContentBackground(.hidden)
        .background(SbuTheme.paper)
        .navigationTitle("Prezzi")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // The decimal pad has no return key.
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Fine") { focused = nil }
                    .accessibilityIdentifier("dismissKeyboard")
            }
        }
        .onChange(of: texts) { RarityPrices.save(texts) }
        .safeAreaInset(edge: .bottom) {
            NavigationLink("Crea i file") { FilesScreen(draft: draft, close: close) }
                .buttonStyle(SbuButtonStyle(.primary))
                .disabled(draft.lines.isEmpty)
                .accessibilityIdentifier("makeFiles")
                .padding(SbuTheme.space4)
                .background(SbuTheme.paper)
        }
    }

    private var draft: SaleDraft {
        SaleDraft(holdings, prices: texts.compactMapValues(PriceText.price)) { library.catalog?.saleCard(id: $0) }
    }

    private var copiesByRarity: [String: Int] {
        holdings.reduce(into: [:]) { counts, holding in
            if let rarity = library.card(holding.copy.cardID)?.rarity { counts[rarity, default: 0] += holding.quantity }
        }
    }

    private func text(_ rarity: String) -> Binding<String> {
        Binding { texts[rarity] ?? "" } set: { texts[rarity] = $0 }
    }
}

#Preview("Light") {
    NavigationStack {
        PricesScreen(holdings: [Holding(copy: CopyKey(game: "lorcana", cardID: "1", language: "it", finish: "normal"), quantity: 2)], close: {})
    }
    .environment(Library())
}

#Preview("Dark") {
    NavigationStack {
        PricesScreen(holdings: [Holding(copy: CopyKey(game: "lorcana", cardID: "1", language: "it", finish: "normal"), quantity: 2)], close: {})
    }
    .environment(Library())
    .preferredColorScheme(.dark)
}
