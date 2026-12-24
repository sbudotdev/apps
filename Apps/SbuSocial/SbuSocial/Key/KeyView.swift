import SbuKit
import SwiftUI

/// The Chiave screen: pair, change or remove the key, lock without it, and the emergency unlocks.
/// Pairing and removing exist only while the Shield is not locked.
struct KeyView: View {
    let shield: ShieldModel

    @Environment(\.dismiss) private var dismiss
    @State private var isConfirmingLock = false
    @State private var isConfirmingRemoval = false
    @State private var isConfirmingEmergency = false

    private var settings: ShieldSettings { shield.settings }

    var body: some View {
        List {
            if !settings.isKeyLocked {
                Section {
                    Button(settings.hasKey ? "Cambia chiave" : "Abbina una chiave", action: pair)
                    if settings.hasKey {
                        Button("Chiudi senza chiave") { isConfirmingLock = true }
                            .confirmationDialog("Per aprire servirà la chiave.", isPresented: $isConfirmingLock, titleVisibility: .visible) {
                                Button("Chiudi a chiave", action: lock)
                                Button("Annulla", role: .cancel) {}
                            }
                        Button("Togli la chiave", role: .destructive) { isConfirmingRemoval = true }
                            .confirmationDialog("Togliere la chiave?", isPresented: $isConfirmingRemoval, titleVisibility: .visible) {
                                Button("Togli la chiave", role: .destructive, action: shield.removeKey)
                                Button("Annulla", role: .cancel) {}
                            }
                    }
                } footer: {
                    // No empty footer: VoiceOver would stop on it.
                    if shield.keyNotice != nil || !settings.hasKey {
                        VStack(alignment: .leading, spacing: SbuTheme.space2) {
                            KeyNoticeText(notice: shield.keyNotice)
                            if !settings.hasKey { explanation }
                        }
                    }
                }
                .listRowBackground(SbuTheme.surfaceRaised)
            }
            if settings.hasKey {
                Section {
                    LabeledContent("Sblocchi di emergenza") {
                        Text(settings.emergencyUnlocksLeft, format: .number)
                            .monospacedDigit()
                    }
                    if settings.isKeyLocked, settings.emergencyUnlocksLeft > 0 {
                        Button("Usa uno sblocco di emergenza", role: .destructive) { isConfirmingEmergency = true }
                            .confirmationDialog("Te ne restano \(settings.emergencyUnlocksLeft).", isPresented: $isConfirmingEmergency, titleVisibility: .visible) {
                                Button("Sblocca", role: .destructive, action: shield.useEmergencyUnlock)
                                Button("Annulla", role: .cancel) {}
                            }
                    }
                } footer: {
                    explanation
                }
                .listRowBackground(SbuTheme.surfaceRaised)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(SbuTheme.paper)
        .navigationTitle("Chiave")
        .onAppear(perform: shield.clearKeyNotice)
        .onDisappear(perform: shield.clearKeyNotice)
    }

    /// With no emergency unlock left, the way out that always works comes first.
    @ViewBuilder private var explanation: some View {
        if settings.hasKey, settings.emergencyUnlocksLeft == 0 {
            Text("Senza chiave e senza sblocchi, elimina Sbu Social: lo Schermo si toglie.")
        } else {
            Text("Va bene qualsiasi tag NFC, anche un adesivo. Lascialo dove non arrivi dal divano.")
        }
    }

    private func pair() {
        Task { await shield.pairKey() }
    }

    private func lock() {
        // Back to Blocco, where the Closure shows.
        if shield.lockWithoutKey() { dismiss() }
    }
}

#Preview("Light") {
    NavigationStack {
        KeyView(shield: ShieldModel(defaults: UserDefaults(suiteName: "preview")!, reader: FakeKeyReader(tags: [])))
    }
}

#Preview("Dark") {
    NavigationStack {
        KeyView(shield: .previewLocked)
    }
    .preferredColorScheme(.dark)
}
