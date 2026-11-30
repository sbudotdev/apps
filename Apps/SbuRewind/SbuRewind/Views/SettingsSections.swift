import SbuKit
import SwiftUI

/// Settings: the Record and the way to forget it, the language of the phrases, the other games.
struct SettingsSections: View {
    @Bindable var store: GameStore

    var body: some View {
        Section {
            LabeledContent("Record") {
                Text(store.record, format: .number).monospacedDigit()
            }
            SbuButton("Azzera il record", kind: .destructive, confirmationTitle: "Azzerare il record?", action: store.resetRecord)
                .listRowInsets(EdgeInsets())
                .disabled(store.record == 0)
        } footer: {
            Text("Il record resta solo su questo iPhone. Le registrazioni restano dentro la partita e non lasciano il telefono.")
        }
        Section {
            Picker("Lingua delle frasi", selection: $store.language) {
                Text("Italiano").tag(PhraseLanguage.italian)
                Text("Inglese").tag(PhraseLanguage.english)
            }
        } footer: {
            Text("Vale per «Frase a caso», per la partita da soli e per la partita del giorno.")
        }
        Section {
            Link("Altri giochi su sbu.dev", destination: URL(string: "https://sbu.dev")!)
        }
    }
}

#Preview("Light") {
    List { SettingsSections(store: GameStore(defaults: UserDefaults(suiteName: "preview.settings")!)) }
}

#Preview("Dark") {
    List { SettingsSections(store: GameStore(defaults: UserDefaults(suiteName: "preview.settings")!)) }
        .preferredColorScheme(.dark)
}
