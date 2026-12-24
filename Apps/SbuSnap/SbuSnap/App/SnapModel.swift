import Foundation
import Observation

/// The app's state: the settings, today's count, and the parts that act on windows.
@Observable
final class SnapModel {
    private enum Key {
        static let shortcuts = "shortcuts"
        static let edges = "edges"
        static let showsIcon = "showsIcon"
        static let gap = "gap"
        static let ignoredApps = "ignoredApps"
        static let tallyDay = "tallyDay"
        static let tallyCount = "tallyCount"
    }

    static let gapRange: ClosedRange<Double> = 0...16

    var shortcuts: ShortcutBook {
        didSet {
            save(shortcuts, forKey: Key.shortcuts)
            registerHotKeys()
        }
    }

    var edges: EdgeSettings {
        didSet { save(edges, forKey: Key.edges) }
    }

    /// With the icon hidden the app answers only to shortcuts and dragging; opening it again brings the icon back.
    var showsIcon: Bool {
        didSet { defaults.set(showsIcon, forKey: Key.showsIcon) }
    }

    /// Points left at the screen edges and between windows.
    var gap: Double {
        didSet {
            defaults.set(gap, forKey: Key.gap)
            engine.gap = gap.rounded()
        }
    }

    var ignoredApps: [SnapApp] {
        didSet {
            save(ignoredApps, forKey: Key.ignoredApps)
            engine.ignoredApps = Set(ignoredApps.map(\.id))
        }
    }

    /// The system keeps this setting; the model only mirrors it.
    var opensAtLogin: Bool {
        didSet {
            guard opensAtLogin != loginItem.isEnabled else { return }
            loginItemFailed = (try? loginItem.setEnabled(opensAtLogin)) == nil
            opensAtLogin = loginItem.isEnabled
        }
    }

    /// While a shortcut is being recorded none answers, so the keys reach the recorder.
    var isRecordingShortcut = false {
        didSet { registerHotKeys() }
    }

    private(set) var tally: PlacedTally
    /// `false` until Accessibility is allowed, and again if it is taken away while the app runs.
    private(set) var isTrusted: Bool
    /// The last command found no window in front. Goes away by itself.
    private(set) var foundNoWindow = false
    /// Shortcuts the system refused because another app holds them.
    private(set) var refusedShortcuts: Set<SnapCommand> = []
    /// The app a command from the panel would act on.
    private(set) var frontApp: SnapApp?
    /// The system refused to change "open at login".
    private(set) var loginItemFailed = false

    @ObservationIgnored private(set) lazy var drag: DragCoordinator = {
        let drag = DragCoordinator(
            engine: engine, displays: displays, settings: { [weak self] in self?.edges ?? EdgeSettings() }, preview: preview)
        drag.onPlaced = { [weak self] in self?.recordPlaced(at: .now) }
        return drag
    }()

    private let defaults: UserDefaults
    private let mover: any WindowMoving
    private let hotKeys: any HotKeyRegistering
    private let loginItem: any LoginItemControlling
    private let preview: any PreviewShowing
    private let displays: () -> [Display]
    private let engine: SnapEngine
    private var watch: Task<Void, Never>?
    private var noticeEnd: Task<Void, Never>?

    init(
        defaults: UserDefaults = .standard, mover: any WindowMoving, hotKeys: any HotKeyRegistering,
        loginItem: any LoginItemControlling, preview: any PreviewShowing, displays: @escaping () -> [Display]
    ) {
        self.defaults = defaults
        self.mover = mover
        self.hotKeys = hotKeys
        self.loginItem = loginItem
        self.preview = preview
        self.displays = displays
        engine = SnapEngine(mover: mover, displays: displays)
        defaults.register(defaults: [Key.showsIcon: true])

        shortcuts = Self.load(Key.shortcuts, from: defaults) ?? ShortcutBook()
        edges = Self.load(Key.edges, from: defaults) ?? EdgeSettings()
        showsIcon = defaults.bool(forKey: Key.showsIcon)
        gap = min(max(defaults.double(forKey: Key.gap), Self.gapRange.lowerBound), Self.gapRange.upperBound)
        ignoredApps = Self.load(Key.ignoredApps, from: defaults) ?? []
        opensAtLogin = loginItem.isEnabled
        tally = PlacedTally(
            day: defaults.object(forKey: Key.tallyDay) as? Date ?? .distantPast,
            count: defaults.integer(forKey: Key.tallyCount))
        isTrusted = mover.isTrusted
        engine.gap = gap.rounded()
        engine.ignoredApps = Set(ignoredApps.map(\.id))
    }

    /// Registers the shortcuts and starts watching the permission. Not called when the app only hosts the tests.
    func start() {
        hotKeys.onHotKey = { [weak self] command in self?.perform(command) }
        registerHotKeys()
        refresh()
        guard watch == nil else { return }
        // macOS has no callback for the permission, given or taken away: look once a second.
        watch = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                self?.refresh()
            }
        }
    }

    /// Reads again what can change outside the app: the permission, the app in front, open at login.
    func refresh() {
        let trusted = mover.isTrusted
        if trusted != isTrusted { isTrusted = trusted }
        let app = mover.frontApp()
        if app != frontApp { frontApp = app }
        let atLogin = loginItem.isEnabled
        if atLogin != opensAtLogin { opensAtLogin = atLogin }
    }

    /// The count to show now: zero after midnight even before the first window of the day.
    func countToday(now: Date = .now) -> Int {
        tally.count(on: now)
    }

    func requestAccess() {
        mover.requestAccess()
    }

    @discardableResult
    func perform(_ command: SnapCommand, at date: Date = .now) -> SnapOutcome {
        let outcome = engine.perform(command)
        if outcome == .placed {
            recordPlaced(at: date)
        }
        if outcome == .noPermission, isTrusted {
            isTrusted = false
        }
        noticeEnd?.cancel()
        foundNoWindow = outcome == .noWindow
        if foundNoWindow {
            noticeEnd = Task { [weak self] in
                try? await Task.sleep(for: .seconds(3))
                guard !Task.isCancelled else { return }
                self?.foundNoWindow = false
            }
        }
        return outcome
    }

    /// Gives a command a shortcut, unless it has no modifier or another command has the same keys.
    func record(_ shortcut: Shortcut, for command: SnapCommand) -> ShortcutIssue? {
        guard shortcut.modifiers.canBeGlobal else { return .needsModifier }
        var book = shortcuts
        if let other = book.set(shortcut, for: command) { return .clash(other) }
        shortcuts = book
        return nil
    }

    func clearShortcut(of command: SnapCommand) {
        shortcuts.clear(command)
    }

    func setShortcutOn(_ isOn: Bool, for command: SnapCommand) {
        shortcuts.setOn(isOn, for: command)
    }

    func resetShortcuts() {
        shortcuts = ShortcutBook()
    }

    var isFrontAppIgnored: Bool {
        frontApp.map(ignoredApps.contains) ?? false
    }

    /// Adds the app in front to the ignored ones, or takes it out.
    func toggleIgnoreFrontApp() {
        guard let frontApp else { return }
        if isFrontAppIgnored {
            stopIgnoring(frontApp)
        } else {
            ignoredApps.append(frontApp)
        }
    }

    func stopIgnoring(_ app: SnapApp) {
        ignoredApps.removeAll { $0 == app }
    }

    #if DEBUG
    /// The mover, for the debug tools that set up a screen.
    var debugMover: any WindowMoving { mover }
    #endif

    private func recordPlaced(at date: Date) {
        tally.record(at: date)
        defaults.set(tally.day, forKey: Key.tallyDay)
        defaults.set(tally.count, forKey: Key.tallyCount)
    }

    private func registerHotKeys() {
        refusedShortcuts = hotKeys.register(isRecordingShortcut ? [:] : shortcuts.active)
    }

    private func save(_ value: some Encodable, forKey key: String) {
        defaults.set(try? JSONEncoder().encode(value), forKey: key)
    }

    private static func load<Value: Decodable>(_ key: String, from defaults: UserDefaults) -> Value? {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(Value.self, from: $0) }
    }
}
