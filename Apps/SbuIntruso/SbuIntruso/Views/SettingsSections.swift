import SwiftUI

/// Settings: the language of the words and questions, and the other games.
struct SettingsSections: View {
    @Bindable var store: GameStore

    var body: some View {
        Section {
            Picker("Lingua delle parole", selection: $store.state.language) {
                Text("Italiano").tag(DeckLanguage.italian)
                Text("Inglese").tag(DeckLanguage.english)
            }
            .accessibilityIdentifier("deckLanguage")
        } footer: {
            Text("Vale per le categorie e le domande incluse. Le tue categorie restano come le hai scritte. Giocatori, gruppi e categorie restano solo su questo iPhone.")
        }
        Section {
            Link("Altri giochi su sbu.dev", destination: URL(string: "https://sbu.dev")!)
        }
    }
}

#Preview("Light") {
    List { SettingsSections(store: GameStore(file: .temporaryDirectory.appending(path: "preview.json"))) }
}

#Preview("Dark") {
    List { SettingsSections(store: GameStore(file: .temporaryDirectory.appending(path: "preview.json"))) }
        .preferredColorScheme(.dark)
}
