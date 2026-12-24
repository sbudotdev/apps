import Foundation
import Testing
@testable import SbuSnap

struct SnapModelTests {
    let defaults: UserDefaults
    let mover = FakeWindowMover()
    let hotKeys = FakeHotKeys()
    let loginItem = FakeLoginItem()
    let preview = FakePreview()

    init() throws {
        let suite = "SnapModelTests-\(UUID().uuidString)"
        defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
    }

    /// A model on the same defaults and the same system: what a relaunch finds.
    func launch() -> SnapModel {
        let model = SnapModel(
            defaults: defaults, mover: mover, hotKeys: hotKeys, loginItem: loginItem, preview: preview,
            displays: { SnapGeometryTests.both })
        model.start()
        return model
    }

    @Test func `the first launch has every shortcut, the edges on, the icon shown and no gap`() {
        let model = launch()
        #expect(model.shortcuts == ShortcutBook())
        #expect(model.edges == EdgeSettings())
        #expect(model.showsIcon)
        #expect(model.gap == 0)
        #expect(model.ignoredApps.isEmpty)
        #expect(model.countToday() == 0)
        #expect(!model.opensAtLogin)
        #expect(hotKeys.registered.count == SnapCommand.allCases.count)
    }

    @Test func `settings survive a relaunch`() {
        let model = launch()
        model.clearShortcut(of: .center)
        model.setShortcutOn(false, for: .maximize)
        model.edges.bottom = false
        model.edges.sharedPause = 1
        model.showsIcon = false
        model.gap = 8
        model.toggleIgnoreFrontApp()

        let again = launch()
        #expect(again.shortcuts[.center] == nil)
        #expect(again.shortcuts[.maximize]?.isOn == false)
        #expect(again.edges.bottom == false)
        #expect(again.edges.sharedPause == 1)
        #expect(!again.showsIcon)
        #expect(again.gap == 8)
        #expect(again.ignoredApps == [SnapApp(id: "dev.example.editor", name: "Editor")])
    }

    @Test func `open at login survives a relaunch`() {
        let model = launch()
        model.opensAtLogin = true
        #expect(loginItem.isEnabled)
        #expect(launch().opensAtLogin)
        launch().opensAtLogin = false
        #expect(!launch().opensAtLogin)
    }

    @Test func `when the system refuses open at login the switch goes back and says so`() {
        let model = launch()
        loginItem.refuses = true
        model.opensAtLogin = true
        #expect(!model.opensAtLogin)
        #expect(model.loginItemFailed)
    }

    @Test func `open at login changed in System Settings shows after a refresh`() throws {
        let model = launch()
        try loginItem.setEnabled(true)
        model.refresh()
        #expect(model.opensAtLogin)
    }

    @Test func `a shortcut places the window and counts it`() {
        let model = launch()
        hotKeys.press(.leftHalf)
        #expect(mover.window?.frame == CGRect(x: 0, y: 25, width: 960, height: 975))
        #expect(model.countToday() == 1)
        // The same shortcut again changes nothing and counts nothing.
        hotKeys.press(.leftHalf)
        #expect(model.countToday() == 1)
        hotKeys.press(.restore)
        #expect(model.countToday() == 1)
    }

    @Test func `the count survives a relaunch and reads zero the next day`() {
        let model = launch()
        let noon = Date(timeIntervalSince1970: 1_798_110_000)
        model.perform(.leftHalf, at: noon)
        model.perform(.rightHalf, at: noon)
        #expect(launch().countToday(now: noon) == 2)
        #expect(launch().countToday(now: noon.addingTimeInterval(86_400)) == 0)
    }

    @Test func `a window dropped on an edge counts too`() async throws {
        let model = launch()
        model.drag.dragged(to: CGPoint(x: 500, y: 110))
        mover.window?.frame.origin = CGPoint(x: 0, y: 400)
        model.drag.dragged(to: CGPoint(x: 0, y: 500))
        // The pointer rests: the coordinator asks again by itself when the rest is over.
        try await Task.sleep(for: .seconds(DragTracker.rest + 0.2))
        #expect(preview.frame == CGRect(x: 0, y: 25, width: 960, height: 975))
        model.drag.dropped()
        #expect(mover.window?.frame == CGRect(x: 0, y: 25, width: 960, height: 975))
        #expect(model.countToday() == 1)
    }

    @Test func `a shortcut switched off or cleared does not answer`() {
        let model = launch()
        model.setShortcutOn(false, for: .leftHalf)
        model.clearShortcut(of: .rightHalf)
        hotKeys.press(.leftHalf)
        hotKeys.press(.rightHalf)
        #expect(mover.setFrames.isEmpty)
        model.setShortcutOn(true, for: .leftHalf)
        hotKeys.press(.leftHalf)
        #expect(mover.setFrames.count == 1)
    }

    @Test func `while a shortcut is recorded none answers`() {
        let model = launch()
        model.isRecordingShortcut = true
        #expect(hotKeys.registered.isEmpty)
        model.isRecordingShortcut = false
        #expect(hotKeys.registered.count == SnapCommand.allCases.count)
    }

    @Test func `a new shortcut is refused without a modifier or when another command has it`() {
        let model = launch()
        #expect(model.record(Shortcut(keyCode: 0, modifiers: .shift, key: "A"), for: .center) == .needsModifier)
        #expect(model.record(Shortcut(keyCode: 124, modifiers: [.control, .option], key: "→"), for: .center) == .clash(.rightHalf))
        #expect(model.shortcuts == ShortcutBook())
        let free = Shortcut(keyCode: 0, modifiers: [.control, .option], key: "A")
        #expect(model.record(free, for: .center) == nil)
        #expect(hotKeys.registered[.center] == free)
    }

    @Test func `shortcuts another app holds are reported`() {
        hotKeys.taken = [.maximize]
        #expect(launch().refusedShortcuts == [.maximize])
    }

    @Test func `reset brings every default back`() {
        let model = launch()
        model.clearShortcut(of: .center)
        model.setShortcutOn(false, for: .maximize)
        model.resetShortcuts()
        #expect(model.shortcuts == ShortcutBook())
        #expect(hotKeys.registered.count == SnapCommand.allCases.count)
    }

    @Test func `the permission taken away while the app runs stops the commands, not the app`() {
        let model = launch()
        #expect(model.isTrusted)
        mover.isTrusted = false
        hotKeys.press(.leftHalf)
        #expect(mover.setFrames.isEmpty)
        #expect(!model.isTrusted)
        // The shortcuts stay registered, and work again as soon as the permission is back.
        #expect(hotKeys.registered.count == SnapCommand.allCases.count)
        mover.isTrusted = true
        model.refresh()
        #expect(model.isTrusted)
        hotKeys.press(.leftHalf)
        #expect(mover.setFrames.count == 1)
    }

    @Test func `asking for the permission goes to the system`() {
        mover.isTrusted = false
        let model = launch()
        #expect(!model.isTrusted)
        model.requestAccess()
        #expect(mover.accessRequests == 1)
    }

    @Test func `with no window in front the model says so, and stops saying it after the next command`() {
        let model = launch()
        let window = mover.window
        mover.window = nil
        #expect(model.perform(.leftHalf) == .noWindow)
        #expect(model.foundNoWindow)
        mover.window = window
        model.perform(.leftHalf)
        #expect(!model.foundNoWindow)
    }

    @Test func `ignoring the app in front stops the commands there, and can be undone`() {
        let model = launch()
        model.refresh()
        #expect(model.frontApp?.name == "Editor")
        model.toggleIgnoreFrontApp()
        #expect(model.isFrontAppIgnored)
        #expect(model.perform(.leftHalf) == .ignored)
        model.toggleIgnoreFrontApp()
        #expect(model.ignoredApps.isEmpty)
        #expect(model.perform(.leftHalf) == .placed)
    }

    @Test func `the gap setting reaches the frames`() {
        let model = launch()
        model.gap = 8
        model.perform(.maximize)
        #expect(mover.window?.frame == CGRect(x: 8, y: 33, width: 1904, height: 959))
    }

    @Test func `a gap saved out of range is brought back in`() {
        defaults.set(400.0, forKey: "gap")
        #expect(launch().gap == 16)
    }
}
