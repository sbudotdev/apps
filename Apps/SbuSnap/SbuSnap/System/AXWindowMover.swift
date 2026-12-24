import AppKit
import ApplicationServices

/// Moves other apps' windows through Accessibility. Documented API only.
final class AXWindowMover: WindowMoving {
    /// Set to act on one process instead of the app in front: the self-test uses it.
    var fixedProcess: pid_t?
    /// The windows seen in this session; a window's index is its `SnapWindow.id`.
    private var elements: [AXUIElement] = []

    var isTrusted: Bool {
        AXIsProcessTrusted()
    }

    func requestAccess() {
        // The system's own request also adds Sbu Snap to the list, switched off.
        _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
        if let pane = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(pane)
        }
    }

    func frontApp() -> SnapApp? {
        guard let app = frontRunningApp(), let id = app.bundleIdentifier else { return nil }
        return SnapApp(id: id, name: app.localizedName ?? id)
    }

    func frontWindow() -> SnapWindow? {
        let app = frontRunningApp()
        guard isTrusted, let process = fixedProcess ?? app?.processIdentifier else { return nil }
        let appElement = AXUIElementCreateApplication(process)
        // A hung app must not hang Sbu Snap.
        AXUIElementSetMessagingTimeout(appElement, 0.5)
        guard let window = element(appElement, kAXFocusedWindowAttribute) ?? element(appElement, kAXMainWindowAttribute)
                ?? (copy(appElement, kAXWindowsAttribute) as? [AXUIElement])?.first,
              let frame = frame(of: window)
        else { return nil }

        let subrole = copy(window, kAXSubroleAttribute) as? String
        let hasTitleBar = [kAXCloseButtonAttribute, kAXMinimizeButtonAttribute, kAXZoomButtonAttribute]
            .contains { element(window, $0) != nil }
        var canMove = DarwinBoolean(false)
        AXUIElementIsAttributeSettable(window, kAXPositionAttribute as CFString, &canMove)
        // A full-screen window covers its whole display while the system is in full-screen presentation.
        let isFullScreen = NSApp.currentSystemPresentationOptions.contains(.fullScreen)
            && ScreenDisplays.current().contains { $0.frame == frame }

        let id = elements.firstIndex { CFEqual($0, window) } ?? {
            elements.append(window)
            return elements.count - 1
        }()
        return SnapWindow(
            id: id, frame: frame, appID: app?.bundleIdentifier, appName: app?.localizedName,
            isMovable: [kAXStandardWindowSubrole, kAXDialogSubrole].contains(subrole ?? "")
                && hasTitleBar && canMove.boolValue && !isFullScreen)
    }

    @discardableResult
    func setFrame(_ frame: CGRect, of window: SnapWindow) -> CGRect? {
        guard elements.indices.contains(window.id) else { return nil }
        let element = elements[window.id]
        var origin = frame.origin
        var size = frame.size
        guard let position = AXValueCreate(.cgPoint, &origin), let extent = AXValueCreate(.cgSize, &size) else { return nil }
        // Size, position, size: the first size is cut to the display the window is leaving, the second one fits
        // the display it arrived on. A window with a minimum size keeps its own and sits at the origin.
        AXUIElementSetAttributeValue(element, kAXSizeAttribute as CFString, extent)
        AXUIElementSetAttributeValue(element, kAXPositionAttribute as CFString, position)
        AXUIElementSetAttributeValue(element, kAXSizeAttribute as CFString, extent)
        return self.frame(of: element)
    }

    /// The app the user sees in front. While Sbu Snap's panel is open Sbu Snap is the active app,
    /// but the menu bar still belongs to the app that was in front.
    private func frontRunningApp() -> NSRunningApplication? {
        let front = NSWorkspace.shared.frontmostApplication
        let app = front?.processIdentifier == ProcessInfo.processInfo.processIdentifier
            ? NSWorkspace.shared.menuBarOwningApplication : front
        return app?.processIdentifier == ProcessInfo.processInfo.processIdentifier ? nil : app
    }

    private func copy(_ element: AXUIElement, _ attribute: String) -> CFTypeRef? {
        var value: CFTypeRef?
        return AXUIElementCopyAttributeValue(element, attribute as CFString, &value) == .success ? value : nil
    }

    private func element(_ parent: AXUIElement, _ attribute: String) -> AXUIElement? {
        guard let value = copy(parent, attribute), CFGetTypeID(value) == AXUIElementGetTypeID() else { return nil }
        return (value as! AXUIElement)
    }

    private func frame(of window: AXUIElement) -> CGRect? {
        guard let position = copy(window, kAXPositionAttribute), let extent = copy(window, kAXSizeAttribute),
              CFGetTypeID(position) == AXValueGetTypeID(), CFGetTypeID(extent) == AXValueGetTypeID()
        else { return nil }
        var origin = CGPoint.zero
        var size = CGSize.zero
        AXValueGetValue(position as! AXValue, .cgPoint, &origin)
        AXValueGetValue(extent as! AXValue, .cgSize, &size)
        return CGRect(origin: origin, size: size)
    }
}
