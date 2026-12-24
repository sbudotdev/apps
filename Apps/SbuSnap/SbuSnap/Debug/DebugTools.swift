#if DEBUG
import AppKit
import SbuKit
import SwiftUI

/// Tools for whoever builds the app, never in a release:
/// `--debug-snapshots <folder>` writes a picture of every screen, light and dark, in the launch language;
/// `--debug-selftest <pid>` runs every command on the first window of that process through the real Accessibility mover.
enum DebugTools {
    static func runIfAsked() {
        let arguments = ProcessInfo.processInfo.arguments
        if let index = arguments.firstIndex(of: "--debug-snapshots"), arguments.indices.contains(index + 1) {
            snapshots(into: URL(fileURLWithPath: arguments[index + 1], isDirectory: true))
            exit(0)
        }
        if let index = arguments.firstIndex(of: "--debug-selftest"), arguments.indices.contains(index + 1), let pid = pid_t(arguments[index + 1]) {
            exit(selfTest(process: pid) ? 0 : 1)
        }
    }

    private static func snapshots(into folder: URL) {
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let language = Locale.preferredLanguages.first?.prefix(2) ?? "it"
        let screens: [(String, () -> AnyView)] = [
            ("panel", { AnyView(SnapPanel().environment(SnapModel.fake(placed: 12))) }),
            ("panel-zero", { AnyView(SnapPanel().environment(SnapModel.fake())) }),
            ("panel-no-window", {
                let model = SnapModel.fake(placed: 1)
                (model.debugMover as? FakeWindowMover)?.window = nil
                model.perform(.leftHalf)
                return AnyView(SnapPanel().environment(model))
            }),
            ("panel-no-permission", { AnyView(SnapPanel().environment(SnapModel.fake(isTrusted: false))) }),
            ("welcome", { AnyView(WelcomeView().environment(SnapModel.fake(isTrusted: false))) }),
            ("settings-shortcuts", {
                let model = SnapModel.fake()
                model.clearShortcut(of: .bottomHalf)
                model.setShortcutOn(false, for: .topHalf)
                _ = model.record(Shortcut(keyCode: 124, modifiers: [.control, .option], key: "→"), for: .leftHalf)
                return AnyView(ShortcutSettings().environment(model).frame(width: 520, height: 1500))
            }),
            ("settings-edges", { AnyView(EdgeSettingsView().environment(SnapModel.fake()).frame(width: 520, height: 620)) }),
            ("settings-general", {
                let model = SnapModel.fake()
                model.gap = 8
                model.toggleIgnoreFrontApp()
                return AnyView(GeneralSettings().environment(model).frame(width: 520, height: 700))
            }),
            ("preview", { AnyView(PreviewShape().frame(width: 480, height: 300).background(SbuTheme.paper)) }),
        ]
        for (name, make) in screens {
            for (scheme, appearance) in [("light", NSAppearance.Name.aqua), ("dark", .darkAqua)] {
                let view = make().environment(\.sbuAccent, .authenticator).tint(SbuTheme.ink)
                let host = NSHostingView(rootView: view)
                let window = NSWindow(contentRect: .zero, styleMask: [.borderless], backing: .buffered, defer: false)
                window.appearance = NSAppearance(named: appearance)
                window.contentView = host
                window.setContentSize(host.fittingSize)
                host.layoutSubtreeIfNeeded()
                // One turn of the run loop lets SwiftUI finish layout and load the fonts.
                RunLoop.current.run(until: Date().addingTimeInterval(0.3))
                // Twice the points, as a Retina display draws it.
                guard let bitmap = NSBitmapImageRep(
                    bitmapDataPlanes: nil, pixelsWide: Int(host.bounds.width) * 2, pixelsHigh: Int(host.bounds.height) * 2,
                    bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                    bytesPerRow: 0, bitsPerPixel: 0)
                else { continue }
                bitmap.size = host.bounds.size
                host.cacheDisplay(in: host.bounds, to: bitmap)
                try? bitmap.representation(using: .png, properties: [:])?
                    .write(to: folder.appendingPathComponent("\(name)-\(scheme)-\(language).png"))
            }
        }
    }

    private static func selfTest(process: pid_t) -> Bool {
        let mover = AXWindowMover()
        mover.fixedProcess = process
        let engine = SnapEngine(mover: mover, displays: { ScreenDisplays.current() })
        print("trusted:", mover.isTrusted, "displays:", ScreenDisplays.current())
        guard let window = mover.frontWindow() else {
            print("no window")
            return false
        }
        print("window:", window)
        let display = ScreenDisplays.current()[SnapGeometry.displayIndex(for: window.frame, in: ScreenDisplays.current()) ?? 0]
        var failures = 0
        for command in SnapCommand.allCases where command.unit != nil {
            let outcome = engine.perform(command)
            let expected = command.frame(in: display.visibleFrame)
            let actual = mover.frontWindow()?.frame
            let isRight = actual == expected
            failures += isRight ? 0 : 1
            print(isRight ? "ok  " : "FAIL", command.rawValue, outcome, "expected", expected ?? .null, "got", actual ?? .null)
        }
        for command in [SnapCommand.center, .nextDisplay, .previousDisplay, .restore] {
            print("    ", command.rawValue, engine.perform(command), mover.frontWindow()?.frame ?? .null)
        }
        let restored = mover.frontWindow()?.frame == window.frame
        print(restored ? "ok   restored to" : "FAIL restored to", mover.frontWindow()?.frame ?? .null)
        let hotKeys = HotKeyCenter()
        let refused = hotKeys.register(ShortcutBook().active)
        print("hot keys refused by the system:", refused.map(\.rawValue).sorted())
        _ = hotKeys.register([:])
        return failures == 0 && restored
    }
}
#endif
