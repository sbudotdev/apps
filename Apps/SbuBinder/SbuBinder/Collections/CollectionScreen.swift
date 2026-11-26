import SbuKit
import SwiftData
import SwiftUI

/// One collection: the copies it holds, how much of each set, the latest cards, and the ways to add more.
struct CollectionScreen: View {
    let collection: CardCollection
    @Environment(Library.self) private var library
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var isScanning = false
    @State private var isSearching = false
    @State private var isRenaming = false
    @State private var isConfirmingDelete = false
    @State private var name = ""

    private var entries: [CollectionEntry] {
        (collection.entries ?? []).filter { $0.game == library.pack.id }.sorted { $0.updatedAt > $1.updatedAt }
    }

    var body: some View {
        let entries = entries
        let owned = Set(entries.map(\.cardID))
        ScrollView {
            VStack(alignment: .leading, spacing: SbuTheme.space6) {
                SbuScreenTitle(verbatim: collection.name, cartiglio: String(localized: "Sbu · Binder · \(library.pack.name)"))
                if entries.isEmpty {
                    SbuEmpty(sentence: "Inquadra una carta: Sbu Binder legge la riga in basso e te la propone.") {
                        Button("Scansiona", systemImage: "camera") { isScanning = true }
                            .buttonStyle(SbuButtonStyle(.primary))
                            .accessibilityIdentifier("scan")
                    }
                } else {
                    SbuFigure(
                        value: collection.copyCount.formatted(),
                        context: Text("\(owned.count) carte diverse"),
                        accessibilityLabel: Text("\(collection.copyCount) copie, \(owned.count) carte diverse")
                    )
                    Button("Scansiona", systemImage: "camera") { isScanning = true }
                        .buttonStyle(SbuButtonStyle(.primary))
                        .accessibilityIdentifier("scan")
                }
                Button("Cerca una carta", systemImage: "magnifyingglass") { isSearching = true }
                    .buttonStyle(SbuButtonStyle(.secondary))
                    .accessibilityIdentifier("search")
                if !entries.isEmpty {
                    section("Per set") {
                        SbuListCard(SetCompletion.of(ownedCardIDs: owned, sets: library.sets, setOfCard: library.setOfCard)) { completion in
                            SetCompletionRow(completion: completion)
                        }
                    }
                    section("Ultime aggiunte") {
                        SbuListCard(Array(entries.prefix(30))) { entry in
                            NavigationLink {
                                CardDetailScreen(cardID: entry.cardID, collection: collection)
                            } label: {
                                EntryRow(entry: entry)
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("entry-\(entry.cardID)-\(entry.finish)-\(entry.language)")
                        }
                    }
                }
            }
            .padding(SbuTheme.space4)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .sbuPaper(grid: entries.isEmpty)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu("Collezione", systemImage: "ellipsis") {
                    Button("Rinomina", systemImage: "pencil") {
                        name = collection.name
                        isRenaming = true
                    }
                    Button("Elimina la collezione", systemImage: "trash", role: .destructive) { isConfirmingDelete = true }
                }
            }
        }
        .alert("Rinomina", isPresented: $isRenaming) {
            TextField("Nome", text: $name)
            Button("Annulla", role: .cancel) {}
            Button("Salva") {
                let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty { collection.name = trimmed }
                try? context.save()
            }
        }
        .confirmationDialog("Eliminare \(collection.name)?", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button("Elimina la collezione", role: .destructive) {
                dismiss()
                CollectionStore(context: context).delete(collection)
            }
        } message: {
            Text("Le carte salvate qui vengono cancellate da questo iPhone.")
        }
        .fullScreenCover(isPresented: $isScanning) {
            ScannerScreen(model: ScanModel(library: library, collection: collection, store: CollectionStore(context: context)))
        }
        .sheet(isPresented: $isSearching) {
            CatalogSearchSheet(collection: collection)
        }
    }

    private func section(_ title: LocalizedStringKey, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: SbuTheme.space2) {
            Text(title)
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }
}

#Preview("Light") {
    NavigationStack { CollectionScreen(collection: .preview) }
        .modelContainer(.preview)
        .environment(Library())
        .environment(\.sbuAccent, .binder)
}

#Preview("Dark") {
    NavigationStack { CollectionScreen(collection: .preview) }
        .modelContainer(.preview)
        .environment(Library())
        .environment(\.sbuAccent, .binder)
        .preferredColorScheme(.dark)
}
