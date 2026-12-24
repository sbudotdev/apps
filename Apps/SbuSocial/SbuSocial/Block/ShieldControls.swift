import SbuKit
import SwiftUI

/// The Shield's switch, the way back to the app picker and the Chiave, in a card under the figure.
struct ShieldControls: View {
    @Bindable var shield: ShieldModel
    let pick: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space4) {
            Toggle("Schermo attivo", isOn: $shield.isOn)
                .sbuAffectsFigure(shield.isOn)
            Divider()
            PostModeRow(shield: shield)
            Divider()
            Button("Cambia le app", action: pick)
            if shield.isKeyAvailable {
                if shield.settings.hasKey {
                    Divider()
                    Button("Chiudi a chiave", action: lock)
                    KeyNoticeText(notice: shield.keyNotice)
                }
                Divider()
                KeyRow(shield: shield)
            }
        }
        .blockCard()
    }

    private func lock() {
        Task { await shield.lockWithKey() }
    }
}

#Preview("Light") {
    ShieldControls(shield: ShieldModel(defaults: UserDefaults(suiteName: "preview")!)) {}
        .padding()
}

#Preview("Dark") {
    ShieldControls(shield: ShieldModel(defaults: UserDefaults(suiteName: "preview")!)) {}
        .padding()
        .preferredColorScheme(.dark)
}
