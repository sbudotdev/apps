import ActivityKit
import DeviceActivity
import FamilyControls
import ManagedSettings
import Observation
import SbuKit
import UserNotifications

/// The Shield's state for Blocco: Screen Time permission, the chosen apps, the switch,
/// focus, the Limite di tempo, Modalità post and the Chiave. Every change saves to the app group and
/// applies the one answer of `ShieldSettings`, as the monitor extension does.
@Observable
final class ShieldModel {
    private(set) var settings: ShieldSettings
    private(set) var isAuthorized: Bool
    /// What the last scan that did not work says.
    private(set) var keyNotice: KeyNotice?
    private(set) var isScanning = false
    /// Counts the locks made in the app, for the Closure.
    private(set) var lockEvents = 0

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let reader: any KeyReading
    /// Screenshots and UI tests: no system prompts.
    @ObservationIgnored private let isDemo: Bool
    @ObservationIgnored private let store = ManagedSettingsStore(named: ShieldSettings.storeName)
    @ObservationIgnored private let center = DeviceActivityCenter()

    init(defaults: UserDefaults = .appGroup, reader: any KeyReading = NFCKeyReader(), isDemo: Bool = false) {
        self.defaults = defaults
        self.reader = reader
        self.isDemo = isDemo
        settings = ShieldSettings.load(from: defaults)
        isAuthorized = AuthorizationCenter.shared.authorizationStatus == .approved
    }

    var postModeEnd: Date? { settings.postModeEnd }
    var focusEnd: Date? { settings.focusEnd }

    /// Asks for Screen Time the first time you choose apps, never earlier.
    func authorize() async -> Bool {
        if !isAuthorized {
            try? await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            isAuthorized = AuthorizationCenter.shared.authorizationStatus == .approved
        }
        return isAuthorized
    }

    func choose(_ selection: FamilyActivitySelection) {
        guard !settings.isKeyLocked else { return }
        settings.selection = selection
        if settings.appCount > 0 || !selection.categoryTokens.isEmpty { settings.isOn = true }
        commit()
    }

    var isOn: Bool {
        get { settings.isOn }
        set {
            guard !settings.isKeyLocked else { return }
            settings.isOn = newValue
            commit()
        }
    }

    // MARK: Focus

    /// Shields the chosen apps from now for `minutes`, whatever the switch says.
    func startFocus(minutes: Int, now: Date = .now) {
        guard !settings.isKeyLocked else { return }
        let end = now.addingTimeInterval(TimeInterval(minutes * 60))
        try? center.startMonitoring(ShieldSettings.focusActivity, during: PostMode.oneOff(from: now, to: end))
        settings.focusEnd = end
        commit()
    }

    func endFocus() {
        center.stopMonitoring([ShieldSettings.focusActivity])
        settings.focusEnd = nil
        commit()
    }

    // MARK: Limite di tempo

    /// The Limite di tempo is reached: the native apps are shielded too until midnight.
    func limitReached(now: Date = .now, calendar: Calendar = .current) {
        let day = ShieldSettings.day(now, calendar: calendar)
        guard settings.limitDay != day, let midnight = calendar.nextDate(after: now, matching: DateComponents(hour: 0), matchingPolicy: .nextTime) else { return }
        try? center.startMonitoring(ShieldSettings.limitActivity, during: PostMode.oneOff(from: now, to: midnight.addingTimeInterval(-1), calendar: calendar))
        settings.limitDay = day
        commit()
    }

    // MARK: Modalità post

    /// Lifts the Shield for 10 minutes, with the countdown on the Lock Screen and in the Dynamic Island.
    func startPostMode(now: Date = .now) {
        guard !settings.isKeyLocked, settings.isShielding(now: now), settings.postModeEnd == nil else { return }
        let end = now.addingTimeInterval(PostMode.duration)
        try? center.startMonitoring(PostMode.activity, during: PostMode.schedule(from: now))
        settings.postModeEnd = end
        commit()
        _ = try? Activity.request(attributes: PostModeAttributes(start: now, end: end),
                                  content: .init(state: .init(), staleDate: end))
    }

    /// Brings the Shield back: when the 10 minutes are up, or early from the Blocco tab.
    func endPostMode() {
        center.stopMonitoring([PostMode.activity])
        settings.postModeEnd = nil
        commit()
        Task {
            for activity in Activity<PostModeAttributes>.activities {
                await activity.end(.init(state: .init(isOver: true), staleDate: nil),
                                   dismissalPolicy: .after(.now.addingTimeInterval(SbuTheme.liveEndDelay)))
            }
        }
    }

    // MARK: Chiave

    /// `false` on a device without NFC: the Chiave is not offered there.
    var isKeyAvailable: Bool { reader.isAvailable }

    /// Two scans of the same tag make it the key; a tag that answers differently each time is refused.
    func pairKey() async {
        guard !settings.isKeyLocked, !isScanning else { return }
        isScanning = true
        defer { isScanning = false }
        guard let first = await scan(String(localized: "Avvicina il tag che vuoi usare come chiave."), refusing: .unstableTag, unless: { _ in true }),
              let second = await scan(String(localized: "Avvicinalo ancora, per conferma."), refusing: .unstableTag, unless: { $0 == first })
        else { return }
        let salt = KeyLock.makeSalt()
        guard let hash = try? KeyLock.pair(first: first, second: second, salt: salt) else {
            keyNotice = .unstableTag
            return
        }
        if KeyLock.setKey(hash: hash, salt: salt, in: &settings) { commit() }
    }

    func removeKey() {
        if KeyLock.removeKey(in: &settings) { commit() }
    }

    func lockWithKey(now: Date = .now) async {
        guard settings.hasKey, !settings.isKeyLocked, await scanKey() != nil else { return }
        lockWithoutKey(now: now)
    }

    /// Also what the App Intent runs: locking never needs the tag, opening always does.
    @discardableResult
    func lockWithoutKey(now: Date = .now) -> Bool {
        guard settings.hasKey, !settings.isKeyLocked else { return false }
        if settings.postModeEnd != nil { endPostMode() }
        guard KeyLock.lock(&settings, now: now) else { return false }
        commit()
        lockEvents += 1
        return true
    }

    func unlockWithKey() async {
        guard settings.isKeyLocked, let identifier = await scanKey() else { return }
        if KeyLock.unlock(&settings, identifier: identifier) { commit() }
    }

    func useEmergencyUnlock() {
        if KeyLock.useEmergency(&settings) { commit() }
    }

    /// Leaving a screen takes the sentence of its last scan with it.
    func clearKeyNotice() {
        keyNotice = nil
    }

    private func scanKey() async -> Data? {
        guard !isScanning else { return nil }
        isScanning = true
        defer { isScanning = false }
        let hash = settings.keyHash
        let salt = settings.keySalt
        return await scan(String(localized: "Avvicina la tua chiave."), refusing: .notYourKey) {
            KeyLock.matches(identifier: $0, hash: hash, salt: salt)
        }
    }

    private func scan(_ message: String, refusing notice: KeyNotice, unless accepts: @escaping @Sendable (Data) -> Bool) async -> Data? {
        keyNotice = nil
        let sentence = String(localized: notice.sentence)
        do {
            return try await reader.read(message: message) { accepts($0) ? nil : sentence }
        } catch {
            switch error {
            case .cancelled: break
            case .refused: keyNotice = notice
            case .failed: keyNotice = .failed
            }
            return nil
        }
    }

    /// When the app comes back: the monitor extension may have changed the Shield meanwhile, or
    /// iOS was late; finished sessions end now.
    func refresh(now: Date = .now, status: AuthorizationStatus? = nil) {
        settings = ShieldSettings.load(from: defaults)
        // Screen Time turned off in Settings took the shields away: the lock goes with them.
        // Only a clear no counts: a status not yet known must not open the lock.
        let status = status ?? (isDemo ? .approved : AuthorizationCenter.shared.authorizationStatus)
        if status == .denied, KeyLock.accessRevoked(&settings) { settings.save(to: defaults) }
        if let end = settings.postModeEnd, end <= now {
            endPostMode()
        } else if settings.postModeEnd == nil, !Activity<PostModeAttributes>.activities.isEmpty {
            endPostMode()
        }
        if let end = settings.focusEnd, end <= now { endFocus() }
        settings.apply(to: store, now: now)
    }

    private func commit() {
        settings.save(to: defaults)
        settings.apply(to: store)
        // The Shield's button is a notification: ask the first time it is used.
        if settings.isOn, !isDemo {
            Task { _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) }
        }
    }
}
