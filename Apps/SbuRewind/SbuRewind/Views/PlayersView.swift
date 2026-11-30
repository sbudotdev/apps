import SbuKit
import SwiftUI

/// Giocatori: from one to six names. One name is the solo game, where the phone reads the phrases.
struct PlayersView: View {
    let store: GameStore
    @State private var names: [String]
    @Environment(\.dismiss) private var dismiss

    init(store: GameStore) {
        self.store = store
        _names = State(initialValue: store.playerNames.isEmpty ? [""] : store.playerNames)
    }

    var body: some View {
        List {
            Section {
                ForEach(names.indices, id: \.self) { index in
                    TextField(GameStore.defaultName(index), text: $names[index])
                        .textContentType(.givenName)
                        .submitLabel(.done)
                }
                .onDelete { names.remove(atOffsets: $0) }
                .deleteDisabled(names.count == 1)
                if names.count < Match.maxPlayers {
                    Button("Aggiungi giocatore", systemImage: "plus") { names.append("") }
                }
            } footer: {
                Text(names.count == 1
                     ? "Da soli il telefono legge cinque frasi e tu le imiti al contrario."
                     : "Ognuno fa da Voce una volta: registra una frase e gli altri la imitano al contrario.")
            }
        }
        .navigationTitle("Giocatori")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Inizia") {
                    store.start(names: names)
                    dismiss()
                }
            }
        }
    }
}

#Preview("Light") {
    NavigationStack { PlayersView(store: GameStore(defaults: UserDefaults(suiteName: "preview.players")!)) }
}

#Preview("Dark") {
    NavigationStack { PlayersView(store: GameStore(defaults: UserDefaults(suiteName: "preview.players")!)) }
        .preferredColorScheme(.dark)
}
