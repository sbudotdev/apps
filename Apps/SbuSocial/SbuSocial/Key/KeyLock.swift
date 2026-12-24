import CryptoKit
import Foundation

/// The Chiave's rules: an NFC tag locks the Shield and only that tag, or one of five emergency
/// unlocks, lifts it. Pure transitions on `ShieldSettings`; each returns whether it happened.
nonisolated enum KeyLock {
    enum PairingError: Error {
        /// The two readings differ: payment cards and phones answer with a new identifier each time.
        case unstableTag
    }

    static func makeSalt() -> Data {
        Data((0..<16).map { _ in UInt8.random(in: .min ... .max) })
    }

    /// The hash to store for a tag read twice in a row. The identifier goes no further than here.
    static func pair(first: Data, second: Data, salt: Data) throws(PairingError) -> Data {
        guard !first.isEmpty, first == second else { throw .unstableTag }
        return Data(SHA256.hash(data: salt + first))
    }

    /// Whether `identifier` is the paired tag. The digest compares in constant time.
    static func matches(identifier: Data, hash: Data?, salt: Data?) -> Bool {
        guard let hash, let salt else { return false }
        return SHA256.hash(data: salt + identifier) == hash
    }

    /// A new key, with all its emergency unlocks. Only while unlocked.
    static func setKey(hash: Data, salt: Data, in settings: inout ShieldSettings) -> Bool {
        guard !settings.isKeyLocked else { return false }
        settings.keyHash = hash
        settings.keySalt = salt
        settings.emergencyLeft = ShieldSettings.emergencyUnlocks
        return true
    }

    /// Only while unlocked. The emergency unlocks used stay used until a new key is paired.
    static func removeKey(in settings: inout ShieldSettings) -> Bool {
        guard !settings.isKeyLocked else { return false }
        settings.keyHash = nil
        settings.keySalt = nil
        return true
    }

    /// Turns the Shield on and locks it. A running Modalità post ends.
    static func lock(_ settings: inout ShieldSettings, now: Date) -> Bool {
        guard settings.hasKey, !settings.isKeyLocked else { return false }
        settings.keyLockedSince = now
        settings.isOn = true
        settings.postModeEnd = nil
        return true
    }

    /// Lifts the Shield if `identifier` is the paired tag. A wrong tag changes nothing.
    static func unlock(_ settings: inout ShieldSettings, identifier: Data) -> Bool {
        guard settings.isKeyLocked, matches(identifier: identifier, hash: settings.keyHash, salt: settings.keySalt) else { return false }
        open(&settings)
        return true
    }

    /// Lifts the Shield without the tag, while there are emergency unlocks left.
    static func useEmergency(_ settings: inout ShieldSettings) -> Bool {
        guard settings.isKeyLocked, settings.emergencyUnlocksLeft > 0 else { return false }
        settings.emergencyLeft = settings.emergencyUnlocksLeft - 1
        open(&settings)
        return true
    }

    /// Screen Time access was turned off in Settings while locked: the shields are gone anyway,
    /// so the lock clears and it counts as one emergency unlock.
    static func accessRevoked(_ settings: inout ShieldSettings) -> Bool {
        guard settings.isKeyLocked else { return false }
        settings.emergencyLeft = max(settings.emergencyUnlocksLeft - 1, 0)
        open(&settings)
        return true
    }

    private static func open(_ settings: inout ShieldSettings) {
        settings.keyLockedSince = nil
        settings.isOn = false
    }
}
