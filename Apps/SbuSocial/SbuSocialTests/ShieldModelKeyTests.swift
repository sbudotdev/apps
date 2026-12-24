import FamilyControls
import Foundation
import Testing
@testable import SbuSocial

/// The Chiave through `ShieldModel`, with a fake reader in place of the NFC sheet.
struct ShieldModelKeyTests {
    private let now = Date(timeIntervalSince1970: 1_792_000_000)
    private let defaults = UserDefaults(suiteName: "ShieldModelKeyTests-\(UUID())")!
    private let key = Data([1])
    private let other = Data([2])

    private func model(tags: [Data]) -> (ShieldModel, FakeKeyReader) {
        let reader = FakeKeyReader(tags: tags)
        return (ShieldModel(defaults: defaults, reader: reader, isDemo: true), reader)
    }

    private func stored() -> ShieldSettings {
        ShieldSettings.load(from: defaults)
    }

    @Test func twoEqualScansPairTheKey() async {
        let (shield, reader) = model(tags: [key, key])
        await shield.pairKey()
        #expect(shield.settings.hasKey)
        #expect(shield.keyNotice == nil)
        #expect(stored().hasKey, "Saved to the app group")
        #expect(reader.messages == [String(localized: "Avvicina il tag che vuoi usare come chiave."), String(localized: "Avvicinalo ancora, per conferma.")])
    }

    @Test func twoDifferentScansPairNothing() async {
        let (shield, reader) = model(tags: [key, other])
        await shield.pairKey()
        #expect(!shield.settings.hasKey)
        #expect(!stored().hasKey)
        #expect(shield.keyNotice == .unstableTag)
        #expect(reader.messages.last == String(localized: KeyNotice.unstableTag.sentence))
    }

    @Test func aClosedSheetSaysNothing() async {
        let (shield, reader) = model(tags: [key])
        reader.isCancelling = true
        await shield.pairKey()
        #expect(!shield.settings.hasKey)
        #expect(shield.keyNotice == nil)
    }

    @Test func theKeyLocksAndOnlyTheKeyOpens() async {
        let (shield, reader) = model(tags: [key, key, key, other, key])
        await shield.pairKey()
        await shield.lockWithKey(now: now)
        #expect(shield.settings.keyLockedSince == now)
        #expect(shield.lockEvents == 1)
        #expect(stored().isKeyLocked)

        await shield.unlockWithKey()
        #expect(shield.settings.isKeyLocked, "A wrong tag leaves it locked")
        #expect(shield.keyNotice == .notYourKey)
        #expect(reader.messages.last == String(localized: KeyNotice.notYourKey.sentence))
        #expect(shield.settings.emergencyUnlocksLeft == 5, "Nothing is counted")

        await shield.unlockWithKey()
        #expect(!shield.settings.isKeyLocked)
        #expect(!shield.settings.isOn)
        #expect(shield.keyNotice == nil)
        #expect(!stored().isKeyLocked)
        #expect(shield.lockEvents == 1, "No Closure on unlock")
    }

    @Test func aWrongTagDoesNotLock() async {
        let (shield, _) = model(tags: [key, key, other])
        await shield.pairKey()
        await shield.lockWithKey(now: now)
        #expect(!shield.settings.isKeyLocked)
        #expect(shield.keyNotice == .notYourKey)
        #expect(shield.lockEvents == 0)
    }

    @Test func lockingWithoutTheTagNeedsAKey() async {
        let (shield, _) = model(tags: [key, key])
        #expect(!shield.lockWithoutKey(now: now))
        await shield.pairKey()
        #expect(shield.lockWithoutKey(now: now))
        #expect(shield.settings.isKeyLocked)
        #expect(!shield.lockWithoutKey(now: now.addingTimeInterval(60)))
        #expect(shield.settings.keyLockedSince == now)
    }

    @Test func whileLockedNothingElseLiftsTheShield() async {
        let (shield, _) = model(tags: [key, key])
        await shield.pairKey()
        shield.lockWithoutKey(now: now)
        let locked = shield.settings

        shield.isOn = false
        shield.startPostMode(now: now)
        shield.startFocus(minutes: 25, now: now)
        shield.choose(FamilyActivitySelection())
        shield.removeKey()
        await shield.pairKey()

        #expect(shield.settings == locked)
        #expect(stored() == locked)
        #expect(shield.settings.isShielding(now: now))
    }

    @Test func aFocusThatEndsWhileLockedLeavesTheShieldUp() async {
        let (shield, _) = model(tags: [key, key])
        await shield.pairKey()
        shield.startFocus(minutes: 25, now: now)
        shield.lockWithoutKey(now: now)
        let later = now.addingTimeInterval(26 * 60)
        shield.refresh(now: later)
        #expect(shield.settings.focusEnd == nil)
        #expect(shield.settings.isKeyLocked)
        #expect(shield.settings.isShielding(now: later))
    }

    @Test func aLimitDayThatEndsWhileLockedLeavesTheShieldUp() async throws {
        let (shield, _) = model(tags: [key, key])
        await shield.pairKey()
        shield.limitReached(now: now)
        shield.lockWithoutKey(now: now)
        // What the monitor extension does at midnight.
        var settings = stored()
        settings.limitDay = nil
        settings.save(to: defaults)
        let tomorrow = now.addingTimeInterval(86_400)
        shield.refresh(now: tomorrow)
        #expect(shield.settings.limitDay == nil)
        #expect(shield.settings.isShielding(now: tomorrow))
    }

    @Test func lockingEndsARunningModalitàPost() async {
        let (shield, _) = model(tags: [key, key])
        await shield.pairKey()
        shield.isOn = true
        shield.startPostMode(now: now)
        #expect(!shield.settings.isShielding(now: now))
        shield.lockWithoutKey(now: now)
        #expect(shield.settings.postModeEnd == nil)
        #expect(shield.settings.isShielding(now: now))
    }

    @Test func anEmergencyUnlockOpensAndIsCounted() async {
        let (shield, _) = model(tags: [key, key])
        await shield.pairKey()
        shield.useEmergencyUnlock()
        #expect(shield.settings.emergencyUnlocksLeft == 5, "Unlocked, there is nothing to open")
        shield.lockWithoutKey(now: now)
        shield.useEmergencyUnlock()
        #expect(!shield.settings.isKeyLocked)
        #expect(stored().emergencyUnlocksLeft == 4)
    }

    @Test func screenTimeTurnedOffClearsTheLock() async {
        let (shield, _) = model(tags: [key, key])
        await shield.pairKey()
        shield.lockWithoutKey(now: now)
        shield.refresh(now: now, status: .approved)
        #expect(shield.settings.isKeyLocked)
        shield.refresh(now: now, status: .notDetermined)
        #expect(shield.settings.isKeyLocked, "Only a clear no from Settings counts")
        shield.refresh(now: now, status: .denied)
        #expect(!shield.settings.isKeyLocked)
        #expect(stored().emergencyUnlocksLeft == 4)
    }

    @Test func theLockSurvivesARelaunch() async {
        let (shield, _) = model(tags: [key, key])
        await shield.pairKey()
        shield.lockWithoutKey(now: now)
        let (relaunched, _) = model(tags: [])
        #expect(relaunched.settings == shield.settings)
        #expect(relaunched.settings.isKeyLocked)
    }
}
