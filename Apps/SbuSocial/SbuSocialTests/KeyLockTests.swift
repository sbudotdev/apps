import Foundation
import Testing
@testable import SbuSocial

struct KeyLockTests {
    private let now = Date(timeIntervalSince1970: 1_792_000_000)
    private let salt = Data(repeating: 7, count: 16)
    private let tag = Data([0x04, 0xA1, 0xB2, 0xC3, 0xD4, 0xE5, 0xF6])
    private let otherTag = Data([0x04, 0x11, 0x22, 0x33, 0x44, 0x55, 0x66])

    private func paired() throws -> ShieldSettings {
        var settings = ShieldSettings()
        let hash = try KeyLock.pair(first: tag, second: tag, salt: salt)
        #expect(KeyLock.setKey(hash: hash, salt: salt, in: &settings))
        return settings
    }

    private func locked() throws -> ShieldSettings {
        var settings = try paired()
        #expect(KeyLock.lock(&settings, now: now))
        return settings
    }

    // MARK: Pairing

    @Test func twoEqualReadingsMakeTheKey() throws {
        let settings = try paired()
        #expect(settings.hasKey)
        #expect(settings.emergencyUnlocksLeft == 5)
        #expect(KeyLock.matches(identifier: tag, hash: settings.keyHash, salt: settings.keySalt))
    }

    nonisolated static let unstableReadings: [(Data, Data)] = [
        (Data([8, 1, 2, 3]), Data([8, 9, 9, 9])),
        (Data([1, 2, 3]), Data([1, 2, 3, 4])),
        (Data(), Data()),
    ]

    @Test(arguments: unstableReadings)
    func twoDifferentReadingsAreRefused(first: Data, second: Data) {
        #expect(throws: KeyLock.PairingError.unstableTag) {
            try KeyLock.pair(first: first, second: second, salt: salt)
        }
    }

    @Test func onlyASaltedHashIsKept() throws {
        let settings = try paired()
        let hash = try #require(settings.keyHash)
        #expect(hash.count == 32)
        #expect(hash != tag)
        #expect(try KeyLock.pair(first: tag, second: tag, salt: Data(repeating: 8, count: 16)) != hash)
        let stored = try JSONEncoder().encode(settings)
        #expect(stored.range(of: tag) == nil)
        #expect(!String(decoding: stored, as: UTF8.self).contains(tag.base64EncodedString()))
    }

    @Test func everySaltIsNew() {
        #expect(KeyLock.makeSalt().count == 16)
        #expect(KeyLock.makeSalt() != KeyLock.makeSalt())
    }

    @Test func withoutAKeyNothingMatchesAndNothingLocks() {
        var settings = ShieldSettings()
        #expect(!KeyLock.matches(identifier: tag, hash: nil, salt: nil))
        #expect(!KeyLock.lock(&settings, now: now))
        #expect(!settings.isKeyLocked)
    }

    // MARK: Lock and unlock

    @Test func lockingTurnsTheShieldOnAndEndsModalitàPost() throws {
        var settings = try paired()
        settings.postModeEnd = now.addingTimeInterval(300)
        #expect(KeyLock.lock(&settings, now: now))
        #expect(settings.keyLockedSince == now)
        #expect(settings.isOn)
        #expect(settings.postModeEnd == nil)
        #expect(settings.isShielding(now: now))
        #expect(!KeyLock.lock(&settings, now: now.addingTimeInterval(60)), "Locking twice keeps the first time")
        #expect(settings.keyLockedSince == now)
    }

    @Test func theKeyOpens() throws {
        var settings = try locked()
        #expect(KeyLock.unlock(&settings, identifier: tag))
        #expect(!settings.isKeyLocked)
        #expect(!settings.isShielding(now: now))
        #expect(settings.hasKey)
        #expect(settings.emergencyUnlocksLeft == 5)
    }

    @Test func aWrongTagChangesNothing() throws {
        var settings = try locked()
        let before = settings
        #expect(!KeyLock.unlock(&settings, identifier: otherTag))
        #expect(!KeyLock.unlock(&settings, identifier: Data()))
        #expect(settings == before)
        #expect(settings.isShielding(now: now))
    }

    @Test func theKeyCannotChangeWhileLocked() throws {
        var settings = try locked()
        let before = settings
        #expect(!KeyLock.setKey(hash: Data([1]), salt: Data([2]), in: &settings))
        #expect(!KeyLock.removeKey(in: &settings))
        #expect(settings == before)
    }

    // MARK: Emergency

    @Test func emergencyUnlocksGoFromFiveToZero() throws {
        var settings = try paired()
        for left in stride(from: 4, through: 0, by: -1) {
            #expect(KeyLock.lock(&settings, now: now))
            #expect(KeyLock.useEmergency(&settings))
            #expect(!settings.isKeyLocked)
            #expect(!settings.isShielding(now: now))
            #expect(settings.emergencyUnlocksLeft == left)
        }
        #expect(KeyLock.lock(&settings, now: now))
        #expect(!KeyLock.useEmergency(&settings), "With none left the Shield stays locked")
        #expect(settings.isKeyLocked)
        #expect(settings.emergencyUnlocksLeft == 0)
        #expect(KeyLock.unlock(&settings, identifier: tag), "The key still opens")
    }

    @Test func anEmergencyUnlockNeedsALock() throws {
        var settings = try paired()
        #expect(!KeyLock.useEmergency(&settings))
        #expect(settings.emergencyUnlocksLeft == 5)
    }

    @Test func onlyANewKeyBringsThemBackToFive() throws {
        var settings = try locked()
        #expect(KeyLock.useEmergency(&settings))
        #expect(KeyLock.removeKey(in: &settings))
        #expect(!settings.hasKey)
        #expect(settings.emergencyUnlocksLeft == 4)
        let hash = try KeyLock.pair(first: otherTag, second: otherTag, salt: salt)
        #expect(KeyLock.setKey(hash: hash, salt: salt, in: &settings))
        #expect(settings.emergencyUnlocksLeft == 5)
    }

    @Test(arguments: [(5, 4), (1, 0), (0, 0)])
    func screenTimeTurnedOffCountsAsAnEmergencyUnlock(left: Int, after: Int) throws {
        var settings = try locked()
        settings.emergencyLeft = left
        #expect(KeyLock.accessRevoked(&settings))
        #expect(!settings.isKeyLocked)
        #expect(settings.emergencyUnlocksLeft == after)
        #expect(!KeyLock.accessRevoked(&settings), "Unlocked, it costs nothing")
        #expect(settings.emergencyUnlocksLeft == after)
    }
}
