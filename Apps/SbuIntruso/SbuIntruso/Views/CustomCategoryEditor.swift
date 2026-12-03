import SbuKit
import SwiftUI

/// A custom category: its name and at least ten words, each with an optional hint.
struct CustomCategoryEditor: View {
    struct Route: Hashable {
        /// `nil` for a new category.
        let id: UUID?
    }

    let store: GameStore
    let route: Route
    @State private var name: String
    @State private var words: [Word]
    @Environment(\.dismiss) private var dismiss

    init(store: GameStore, route: Route) {
        self.store = store
        self.route = route
        let existing = store.state.customCategories.first { $0.id == route.id }
        _name = State(initialValue: existing?.name ?? "")
        _words = State(initialValue: existing?.words ?? Array(repeating: Word(word: ""), count: CustomCategory.minimumWords))
    }

    private var filledWords: Int {
        words.filter { !$0.word.trimmingCharacters(in: .whitespaces).isEmpty }.count
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && filledWords >= CustomCategory.minimumWords
    }

    var body: some View {
        Form {
            Section {
                TextField("Nome", text: $name)
                    .accessibilityIdentifier("categoryName")
            }
            Section {
                ForEach($words.indices, id: \.self) { index in
                    VStack(alignment: .leading) {
                        TextField("Parola \(index + 1)", text: $words[index].word)
                            .accessibilityIdentifier("word\(index)")
                        TextField("Indizio (facoltativo)", text: Binding { words[index].hint ?? "" } set: { words[index].hint = $0 })
                            .font(SbuTheme.footnote)
                            .foregroundStyle(SbuTheme.inkMuted)
                    }
                }
                .onDelete { words.remove(atOffsets: $0) }
                Button("Aggiungi parola") { words.append(Word(word: "")) }
            } header: {
                Text("Parole")
            } footer: {
                Text("Almeno \(CustomCategory.minimumWords) parole, ne hai \(filledWords). L'indizio lo vede solo l'intruso: una parola vicina, non un sinonimo.")
            }
            if let id = route.id, let category = store.state.customCategories.first(where: { $0.id == id }) {
                Section {
                    SbuButton("Elimina categoria", kind: .destructive, confirmationTitle: "Eliminare «\(category.name)»?") {
                        store.deleteCustomCategory(category)
                        dismiss()
                    }
                    .listRowInsets(EdgeInsets())
                }
            }
        }
        .navigationTitle(route.id == nil ? "Nuova categoria" : "Modifica categoria")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Salva") {
                    store.saveCustomCategory(id: route.id ?? UUID(), name: name, words: words)
                    dismiss()
                }
                .disabled(!canSave)
                .accessibilityIdentifier("saveCategory")
            }
        }
    }
}

#Preview("Light") {
    NavigationStack { CustomCategoryEditor(store: GameStore(file: .temporaryDirectory.appending(path: "preview.json")), route: .init(id: nil)) }
}

#Preview("Dark") {
    NavigationStack { CustomCategoryEditor(store: GameStore(file: .temporaryDirectory.appending(path: "preview.json")), route: .init(id: nil)) }
        .preferredColorScheme(.dark)
}
