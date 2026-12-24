import AppKit
import Observation

/// Listens for the next key combination and gives it to one command. One recording at a time.
@Observable
final class ShortcutRecorder {
    /// The command waiting for its keys.
    private(set) var command: SnapCommand?
    /// Why the last keys were not taken, per command.
    private(set) var issues: [SnapCommand: ShortcutIssue] = [:]

    @ObservationIgnored private var monitor: Any?
    @ObservationIgnored private weak var model: SnapModel?

    func start(_ command: SnapCommand, model: SnapModel) {
        stop()
        self.command = command
        self.model = model
        issues[command] = nil
        model.isRecordingShortcut = true
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            let keyCode = event.keyCode
            let flags = event.modifierFlags
            let characters = event.charactersIgnoringModifiers
            MainActor.assumeIsolated {
                self?.pressed(keyCode: keyCode, flags: flags, characters: characters)
            }
            // The keys are for the recorder: they must not type or ring in the window.
            return nil
        }
    }

    func stop() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        command = nil
        model?.isRecordingShortcut = false
    }

    func clearIssue(of command: SnapCommand) {
        issues[command] = nil
    }

    func clearIssues() {
        issues = [:]
    }

    private func pressed(keyCode: UInt16, flags: NSEvent.ModifierFlags, characters: String?) {
        guard let command, let model else { return }
        var modifiers: ShortcutModifiers = []
        if flags.contains(.control) { modifiers.insert(.control) }
        if flags.contains(.option) { modifiers.insert(.option) }
        if flags.contains(.shift) { modifiers.insert(.shift) }
        if flags.contains(.command) { modifiers.insert(.command) }
        // Escape alone leaves the shortcut as it was.
        if keyCode == 53, modifiers.isEmpty { return stop() }
        guard let key = ShortcutKey.label(keyCode: keyCode, characters: characters) else { return }
        issues[command] = model.record(Shortcut(keyCode: keyCode, modifiers: modifiers, key: key), for: command)
        stop()
    }
}
