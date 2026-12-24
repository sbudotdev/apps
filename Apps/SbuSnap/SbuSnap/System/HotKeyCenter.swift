import Carbon.HIToolbox

/// Global shortcuts through `RegisterEventHotKey`: public, and it needs no permission.
final class HotKeyCenter: HotKeyRegistering {
    var onHotKey: ((SnapCommand) -> Void)?

    private var registered: [EventHotKeyRef] = []
    private var handler: EventHandlerRef?
    /// "SNAP": tells Sbu Snap's shortcuts from any other in the process.
    private static let signature: OSType = 0x534E_4150

    init() {
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let callback: EventHandlerUPP = { _, event, userData in
            var id = EventHotKeyID()
            GetEventParameter(
                event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID), nil,
                MemoryLayout<EventHotKeyID>.size, nil, &id)
            let index = Int(id.id)
            let address = Int(bitPattern: userData)
            // Carbon delivers hot keys on the main thread.
            MainActor.assumeIsolated {
                guard let pointer = UnsafeRawPointer(bitPattern: address), SnapCommand.allCases.indices.contains(index) else { return }
                let center = Unmanaged<HotKeyCenter>.fromOpaque(pointer).takeUnretainedValue()
                center.onHotKey?(SnapCommand.allCases[index])
            }
            return noErr
        }
        InstallEventHandler(GetEventDispatcherTarget(), callback, 1, &spec, Unmanaged.passUnretained(self).toOpaque(), &handler)
    }

    func register(_ shortcuts: [SnapCommand: Shortcut]) -> Set<SnapCommand> {
        registered.forEach { UnregisterEventHotKey($0) }
        registered = []
        var refused: Set<SnapCommand> = []
        for (index, command) in SnapCommand.allCases.enumerated() {
            guard let shortcut = shortcuts[command] else { continue }
            var modifiers = 0
            if shortcut.modifiers.contains(.control) { modifiers |= controlKey }
            if shortcut.modifiers.contains(.option) { modifiers |= optionKey }
            if shortcut.modifiers.contains(.shift) { modifiers |= shiftKey }
            if shortcut.modifiers.contains(.command) { modifiers |= cmdKey }
            var reference: EventHotKeyRef?
            let status = RegisterEventHotKey(
                UInt32(shortcut.keyCode), UInt32(modifiers), EventHotKeyID(signature: Self.signature, id: UInt32(index)),
                GetEventDispatcherTarget(), 0, &reference)
            if status == noErr, let reference {
                registered.append(reference)
            } else {
                refused.insert(command)
            }
        }
        return refused
    }
}
