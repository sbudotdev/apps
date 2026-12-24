import SbuKit
import SwiftUI

/// The Settings window: two choices, then what Sbu promises.
struct SettingsView: View {
    @Bindable var settings: DiskSettings

    // ponytail: literal URL, always valid.
    private static let site = URL(string: "https://sbu.dev")!

    var body: some View {
        Form {
            Section {
                Toggle("Mostra i file nascosti nell'elenco", isOn: $settings.showsHidden)
                Picker("Unità", selection: $settings.units) {
                    Text("Decimali, come il Finder (1 GB = 1000 MB)").tag(ByteUnits.decimal)
                    Text("Binarie (1 GB = 1024 MB)").tag(ByteUnits.binary)
                }
                .pickerStyle(.radioGroup)
            }
            Section("Sbu Disk") {
                Text("Nessun abbonamento · nessun acquisto in-app · nessun account · nessuna pubblicità · nessun tracking · dati solo su questo Mac.")
                    .fixedSize(horizontal: false, vertical: true)
                Text("Sbu Disk non cancella mai nulla: sposta nel Cestino, e solo quando lo chiedi.")
                    .fixedSize(horizontal: false, vertical: true)
                Link("Parte di sbu.dev", destination: Self.site)
                    .foregroundStyle(SbuTheme.ink)
                    .underline()
            }
            Section("Licenze") {
                Text("I caratteri Bricolage Grotesque e IBM Plex Mono sono distribuiti con la SIL Open Font License 1.1.")
                    .font(SbuTheme.footnote)
                    .foregroundStyle(SbuTheme.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .formStyle(.grouped)
        .frame(width: 480)
        .tint(SbuTheme.ink)
    }
}

#Preview("Light") {
    SettingsView(settings: DiskSettings())
}

#Preview("Dark") {
    SettingsView(settings: DiskSettings())
        .preferredColorScheme(.dark)
}
