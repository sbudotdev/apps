import SbuKit
import SwiftUI

/// Settings, Generale: open at login, the menu bar icon, the gap, ignored apps, and what the app promises.
struct GeneralSettings: View {
    @Environment(SnapModel.self) private var model

    var body: some View {
        @Bindable var model = model
        Form {
            Section {
                Toggle("Apri al login", isOn: $model.opensAtLogin)
                if model.loginItemFailed {
                    Label("macOS non ha cambiato l'apertura al login. Controlla in Impostazioni di Sistema, Generali, Elementi login.",
                          systemImage: "exclamationmark.triangle")
                        .font(SbuTheme.footnote)
                        .foregroundStyle(SbuTheme.danger)
                }
                Toggle(isOn: $model.showsIcon) {
                    Text("Mostra l'icona nella barra dei menu")
                    Text("Senza icona restano le scorciatoie e i bordi. Per farla tornare, apri di nuovo Sbu Snap.")
                }
            }
            Section {
                LabeledContent {
                    Slider(value: $model.gap, in: SnapModel.gapRange, step: 1) {
                        Text("Spazio tra le finestre")
                    }
                    .labelsHidden()
                    .accessibilityValue(Text(gap))
                } label: {
                    Text("Spazio tra le finestre")
                    Text(gap)
                        .monospacedDigit()
                }
            } footer: {
                Text("Lo stesso spazio resta anche ai bordi dello schermo.")
            }
            Section {
                if model.ignoredApps.isEmpty {
                    Text("Nessuna. Con un'app davanti, apri il pannello e scegli «Ignora».")
                        .foregroundStyle(SbuTheme.inkMuted)
                }
                ForEach(model.ignoredApps) { app in
                    LabeledContent(app.name) {
                        Button("Togli") { model.stopIgnoring(app) }
                            .accessibilityLabel(Text("Togli \(app.name) dalle app ignorate"))
                    }
                }
            } header: {
                Text("App ignorate")
            } footer: {
                Text("In queste app le scorciatoie e i bordi non fanno nulla.")
            }
            AboutSection()
        }
        .formStyle(.grouped)
    }

    private var gap: String {
        model.gap == 0 ? String(localized: "Nessuno") : String(localized: "\(Int(model.gap)) pt")
    }
}

// The previews stand on the fakes, which a release build does not carry.
#if DEBUG
#Preview("Light") {
    GeneralSettings()
        .environment(SnapModel.preview)
}

#Preview("Dark") {
    GeneralSettings()
        .environment(SnapModel.preview)
        .preferredColorScheme(.dark)
}
#endif
