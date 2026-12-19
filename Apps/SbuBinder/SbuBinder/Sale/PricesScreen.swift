import SbuKit
import SwiftUI

/// Second step: a price for each rarity that is going out.
struct PricesScreen: View {
    let holdings: [Holding]
    let close: () -> Void
    @Environment(Library.self) private var library
    @State private var texts = RarityPrices.load()
    @FocusState private var focused: String?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let draft = draft
        let counts = copiesByRarity()
        let byHand = copiesByRarity(unpricedOnly: true).filter { !RarityPrices.rarities.contains($0.key) }.sorted { $0.key < $1.key }
        let priced = RarityPrices.rarities.filter { counts[$0] != nil }
        let foils = RarityPrices.foilCopies(in: holdings, plainFinish: library.pack.finishes.first?.id ?? "") { library.card($0)?.rarity }
        let notices = VStack(alignment: .leading, spacing: SbuTheme.space2) {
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
        .foregroundStyle(SbuTheme.inkMuted)
        List {
            if !priced.isEmpty {
                Section {
                    ForEach(priced, id: \.self) { rarity in
                        row(rarity, copies: counts[rarity] ?? 0)
                    }
                } header: {
                    Text("Prezzo di una copia")
                } footer: {
                    notices
                }
            } else if foils > 0 || draft.copiesWithoutPrice > 0 || draft.unknownCopies > 0 {
                Section { EmptyView() } footer: { notices }
            }
            if !byHand.isEmpty {
                Section {
                    ForEach(Array(byHand.enumerated()), id: \.element.key) { index, rarity in
                        VStack(alignment: .leading) {
                            Text(LocalizedStringKey(rarity.key))
                            Text("\(rarity.value) copie")
                                .font(.subheadline)
                                .foregroundStyle(SbuTheme.inkMuted)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier(index == 0 ? "pricedByHand" : "pricedByHand-\(rarity.key)")
                    }
                } header: {
                    Text("Da prezzare a mano")
                } footer: {
                    Text("Il valore cambia troppo da carta a carta: per ora restano fuori dai file.")
                        .foregroundStyle(SbuTheme.inkMuted)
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

    private func row(_ rarity: String, copies: Int) -> some View {
        let typed = texts[rarity] ?? ""
        let isRefused = !typed.isEmpty && PriceText.price(typed) == nil
        // At accessibility sizes the name and the field would each get half a line, and the name breaks mid-word.
        let isLarge = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: SbuTheme.space2)) : AnyLayout(HStackLayout(spacing: SbuTheme.space3))
        return layout {
            VStack(alignment: .leading) {
                Text(LocalizedStringKey(rarity))
                if isRefused {
                    Label("Scrivi un prezzo come 0,20", systemImage: "exclamationmark.circle")
                        .font(.subheadline)
                        .foregroundStyle(SbuTheme.ink)
                } else {
                    Text("\(copies) copie")
                        .font(.subheadline)
                        .foregroundStyle(SbuTheme.inkMuted)
                }
            }
            if !isLarge { Spacer() }
            HStack(spacing: SbuTheme.space3) {
                TextField(LocalizedStringKey(rarity), text: text(rarity), prompt: Text(verbatim: "0,00"))
                    .keyboardType(.decimalPad)
                    .focused($focused, equals: rarity)
                    .multilineTextAlignment(isLarge ? .leading : .trailing)
                    .monospacedDigit()
                    .accessibilityIdentifier("price-\(rarity)")
                Text(verbatim: "€")
            }
        }
    }

    private var draft: SaleDraft {
        SaleDraft(holdings, prices: texts.compactMapValues(PriceText.price)) { library.catalog?.saleCard(id: $0) }
    }

    private func copiesByRarity(unpricedOnly: Bool = false) -> [String: Int] {
        holdings.reduce(into: [:]) { counts, holding in
            guard !unpricedOnly || holding.price == nil else { return }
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
