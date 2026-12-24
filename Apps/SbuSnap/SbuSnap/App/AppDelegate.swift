import AppKit

/// Owns the model and starts the parts that listen to the whole system.
final class AppDelegate: NSObject, NSApplicationDelegate {
    let model = SnapModel(
        mover: AXWindowMover(), hotKeys: HotKeyCenter(), loginItem: LoginItem(), preview: PreviewPanel(),
        displays: { ScreenDisplays.current() })

    /// The app is only the host of the unit tests, or runs a debug tool: it must not take shortcuts or watch the mouse.
    static let isQuiet: Bool = {
        let process = ProcessInfo.processInfo
        #if DEBUG
        if process.arguments.contains(where: { $0.hasPrefix("--debug-") }) { return true }
        #endif
        return process.environment["XCTestConfigurationFilePath"] != nil
    }()

    private var dragMonitor: DragMonitor?

    func applicationDidFinishLaunching(_ notification: Notification) {
        #if DEBUG
        DebugTools.runIfAsked()
        #endif
        guard !Self.isQuiet else { return }
        model.start()
        dragMonitor = DragMonitor(coordinator: model.drag)
        dragMonitor?.start()
    }

    /// Opening the app while it runs: with the icon hidden this is the way back to the panel.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        model.showsIcon = true
        return true
    }
}
