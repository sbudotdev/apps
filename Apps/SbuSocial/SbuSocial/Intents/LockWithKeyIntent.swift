import AppIntents

/// "Chiudi a chiave" for Shortcuts. With the NFC automation there, touching a tag locks the Shield
/// without opening the app. It only locks: no intent ever opens, that takes the key in your hand.
struct LockWithKeyIntent: AppIntent {
    static let title: LocalizedStringResource = "Chiudi a chiave"
    static let description = IntentDescription("Chiude lo Schermo a chiave. Per aprire servirà la chiave.")

    @Dependency private var shield: ShieldModel

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        // The monitor extension may have changed the Shield since the app last looked.
        shield.refresh()
        guard shield.settings.isKeyLocked || shield.lockWithoutKey() else { throw LockWithKeyError.noKey }
        return .result(dialog: "Chiuso a chiave")
    }
}
