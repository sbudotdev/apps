import AppIntents

/// What Sbu Social offers to Shortcuts and Siri: locking, never opening.
struct SocialShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: LockWithKeyIntent(), phrases: ["Chiudi a chiave con \(.applicationName)"],
                    shortTitle: "Chiudi a chiave", systemImageName: "key")
    }
}
