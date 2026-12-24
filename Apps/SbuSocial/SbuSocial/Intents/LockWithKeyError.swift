import Foundation

/// Why "Chiudi a chiave" could not lock from Shortcuts.
nonisolated enum LockWithKeyError: Error, CustomLocalizedStringResourceConvertible {
    case noKey

    var localizedStringResource: LocalizedStringResource {
        "Prima abbina una chiave in Sbu Social."
    }
}
