import SbuKit
import SwiftData
import SwiftUI

/// The tool screen: every collection, and the copies they hold in all.
struct CollectionsScreen: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \CardCollection.createdAt) private var collections: [CardCollection]
    @State private var isNaming = false
    @State private var newName = ""
    @State private var opened: CardCollection?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SbuTheme.space6) {
                SbuScreenTitle("Collezioni", cartiglio: String(localized: "Sbu · Binder · \(Date.now.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated)))"))
                if collections.isEmpty {
                    SbuEmpty(sentence: "Crea la tua prima collezione, poi inquadra le carte.") {
                        Button("Crea una collezione") { isNaming = true }
                            .buttonStyle(SbuButtonStyle(.primary))
                            .accessibilityIdentifier("createFirst")
                    }
                } else {
                    let copies = collections.reduce(0) { $0 + $1.copyCount }
                    SbuFigure(
                        value: copies.formatted(),
                        fullStop: copies > 0 ? .set : .waiting,
                        context: Text("\(collections.count) collezioni"),
                        accessibilityLabel: Text("\(copies) carte in \(collections.count) collezioni")
                    )
                    SbuListCard(collections) { collection in
                        Button { opened = collection } label: {
                            HStack {
                                Text(collection.name)
                                Spacer()
                                Text(collection.copyCount.formatted())
                                    .monospacedDigit()
                                    .foregroundStyle(SbuTheme.inkMuted)
                                Image(systemName: "chevron.forward")
                                    .font(.footnote.weight(.medium))
                                    .foregroundStyle(SbuTheme.inkMuted)
                                    .accessibilityHidden(true)
                            }
                            // The whole row takes the tap, the gap before the count included.
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("collection-\(collection.name)")
                        .accessibilityLabel(Text("\(collection.name), \(collection.copyCount) carte"))
                    }
                }
            }
            .padding(SbuTheme.space4)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .sbuPaper(grid: collections.isEmpty)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Nuova collezione", systemImage: "plus") { isNaming = true }
            }
        }
        .navigationDestination(item: $opened) { CollectionScreen(collection: $0) }
        .alert("Nuova collezione", isPresented: $isNaming) {
            TextField("Nome", text: $newName)
                .accessibilityIdentifier("collectionName")
            Button("Annulla", role: .cancel) { newName = "" }
            Button("Crea", action: create)
        }
    }

    private func create() {
        let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        newName = ""
        let collection = CardCollection(name: name.isEmpty ? String(localized: "Collezione") : name)
        context.insert(collection)
        try? context.save()
        opened = collection
    }
}

#Preview("Light") {
    NavigationStack { CollectionsScreen() }
        .modelContainer(.preview)
        .environment(Library())
        .environment(\.sbuAccent, .binder)
}

#Preview("Dark") {
    NavigationStack { CollectionsScreen() }
        .modelContainer(.preview)
        .environment(Library())
        .environment(\.sbuAccent, .binder)
        .preferredColorScheme(.dark)
}
