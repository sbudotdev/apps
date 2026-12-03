import SbuKit
import SwiftUI

/// Categorie: the bundled ones and the person's own, each checked or not.
struct CategoriesView: View {
    struct Route: Hashable {}

    @Bindable var store: GameStore

    private var allIDs: Set<String> {
        Set(Category.bundledIDs + store.state.customCategories.map(\.id.uuidString))
    }

    var body: some View {
        List {
            Section {
                Button(store.state.settings.categoryIDs.isSuperset(of: allIDs) ? "Togli tutte" : "Scegli tutte") {
                    store.state.settings.categoryIDs = store.state.settings.categoryIDs.isSuperset(of: allIDs) ? [] : allIDs
                }
            }
            Section {
                ForEach(store.library.categories) { category in
                    Toggle(isOn: selection(category.id)) {
                        Label(category.title, systemImage: category.symbol)
                    }
                    .toggleStyle(SbuCheckboxStyle())
                }
            } footer: {
                Text("\(store.library.categories.count) categorie da 50 parole, scritte a mano, ognuna con il suo indizio.")
            }
            Section("Le tue categorie") {
                ForEach(store.state.customCategories) { category in
                    HStack {
                        Toggle(category.name, isOn: selection(category.id.uuidString))
                            .toggleStyle(SbuCheckboxStyle())
                        NavigationLink(value: CustomCategoryEditor.Route(id: category.id)) {
                            Text("\(category.words.count) parole")
                                .foregroundStyle(SbuTheme.inkMuted)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                        .accessibilityLabel(Text("Modifica \(category.name)"))
                    }
                }
                NavigationLink("Nuova categoria", value: CustomCategoryEditor.Route(id: nil))
                    .accessibilityIdentifier("newCategory")
            }
        }
        .navigationTitle("Categorie")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func selection(_ id: String) -> Binding<Bool> {
        Binding {
            store.state.settings.categoryIDs.contains(id)
        } set: { isOn in
            if isOn { store.state.settings.categoryIDs.insert(id) } else { store.state.settings.categoryIDs.remove(id) }
        }
    }
}

#Preview("Light") {
    NavigationStack { CategoriesView(store: GameStore(file: .temporaryDirectory.appending(path: "preview.json"))) }
}

#Preview("Dark") {
    NavigationStack { CategoriesView(store: GameStore(file: .temporaryDirectory.appending(path: "preview.json"))) }
        .preferredColorScheme(.dark)
}
