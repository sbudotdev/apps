#if DEBUG
import AppKit
import SbuKit
import SwiftUI

/// `-SbuDiskSnapshots YES` renders every screen on fakes into PNGs in the app's temporary folder,
/// then quits: QA screenshots without Screen Recording and without touching a real disk.
/// `-SbuDiskSnapshotSuffix it-dark` names the set, `-SbuDiskSnapshotDark YES` draws it dark.
enum DebugSnapshots {
    static var isRequested: Bool { UserDefaults.standard.bool(forKey: "SbuDiskSnapshots") }

    static func runIfRequested() {
        guard isRequested else { return }
        let folder = URL(filePath: NSTemporaryDirectory()).appending(path: "snapshots")
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let suffix = UserDefaults.standard.string(forKey: "SbuDiskSnapshotSuffix").map { "-" + $0 } ?? ""
        let settings = DiskSettings(defaults: UserDefaults(suiteName: "dev.sbu.disk.snapshots") ?? .standard)
        settings.showsHidden = true
        settings.units = .decimal
        let size = NSSize(width: 980, height: 800)

        Task {
            // Out of the SwiftUI update that starts the app.
            try? await Task.sleep(for: .seconds(1))
            var shots: [(String, NSWindow)] = []

            let idle = DiskModel.preview(settings: settings)
            shots.append(("disks", window(RootView().environment(idle), size: size)))

            let busy = DiskModel.preview(scanner: FakeScanner(hangs: true), settings: settings)
            busy.analyze(FakeVolumes.startup.url)
            busy.analyze(FakeVolumes.network.url)
            shots.append(("disks-scanning", window(RootView().environment(busy), size: size)))

            let stopped = DiskModel.preview(scanner: FakeScanner(error: .unreachable), settings: settings)
            stopped.analyze(FakeVolumes.external.url)
            shots.append(("disks-stopped", window(RootView().environment(stopped), size: size)))

            let root = DiskModel.preview(scanner: FakeScanner(unreadableCount: 1), settings: settings)
            root.analyze(FakeVolumes.startup.url)
            shots.append(("map-root", window(RootView().environment(root), size: size)))

            let home = DiskModel.preview(settings: settings)
            home.map = .preview(settings: settings)
            home.map?.selection = home.map?.items.first?.id
            shots.append(("map", window(RootView().environment(home), size: size)))

            let collected = DiskModel.preview(settings: settings)
            collected.map = .preview(collected: true, settings: settings)
            shots.append(("map-collected", window(RootView().environment(collected), size: size)))

            let empty = DiskModel.preview(scanner: FakeScanner(tree: FakeTree.Builder().folder("Vuota") { _ in [] }), settings: settings)
            empty.analyzeFolder()
            shots.append(("map-empty", window(RootView().environment(empty), size: size)))

            // Long names, a deep path, big numbers, an unreadable folder, a failed move.
            let long = "Registrazioni del corso di fotografia analogica in bianco e nero, seconda edizione riveduta"
            let deep = FakeTree.Builder().folder("Archivio fotografico di famiglia") { b in
                [b.folder(long) { b in [b.folder(long + " (copia)") { b in [b.folder("2019") { b in [b.folder("Agosto") { b in
                    [b.file(long + " - parte prima.mov", 1_234_000_000_000), b.file("b.mov", 987_000_000_000), b.folder("Privato", kind: .unreadable) { _ in [] }, b.file("vuoto.txt", 0)]
                        + (0..<400).map { b.file("scatto \($0).dng", Int64(40_000_000 + $0 * 1000)) }
                }] }] }] }]
            }
            let stress = DiskModel.preview(settings: settings)
            let stressMap = DiskMap(
                result: ScanResult(root: deep, itemCount: deep.itemCount, unreadableCount: 1), rootURL: URL(filePath: "/Volumes/Archivio"), settings: settings,
                policy: CollectPolicy(appPath: "/Applications/Sbu Disk.app", homePath: "/Users/giulia"), trasher: FakeTrasher(busy: [long + " - parte prima.mov"])
            )
            stressMap.enter([1, 2, 3, 4])
            stressMap.collect([5])
            stressMap.collect([6])
            _ = await stressMap.moveToTrash()
            stressMap.selection = stressMap.items.first?.id
            stress.map = stressMap
            shots.append(("map-stress", window(RootView().environment(stress), size: NSSize(width: 780, height: 540))))
            shots.append(("collector-stress", window(CollectorSheet(map: stressMap).environment(stress), size: NSSize(width: 600, height: 480))))

            let sheetMap = DiskMap.preview(collected: true, settings: settings)
            shots.append(("collector", window(CollectorSheet(map: sheetMap).environment(collected), size: NSSize(width: 600, height: 480))))

            let after = DiskModel.preview(settings: settings)
            after.map = .preview(collected: true, settings: settings)
            await after.moveToTrash()
            shots.append(("disks-closure", window(RootView().environment(after), size: size)))

            shots.append(("settings", window(SettingsView(settings: settings), size: NSSize(width: 480, height: 520))))

            try? await Task.sleep(for: .seconds(1))
            for (name, window) in shots where name == "disks-closure" {
                save(window, folder.appending(path: "\(name)\(suffix).png"))
            }
            try? await Task.sleep(for: .seconds(3))
            for (name, window) in shots {
                save(window, folder.appending(path: "\(name == "disks-closure" ? "disks-after" : name)\(suffix).png"))
            }
            FileHandle.standardError.write(Data("SNAPSHOTS \(folder.path(percentEncoded: false))\n".utf8))
            NSApp.terminate(nil)
        }
    }

    private static func window(_ view: some View, size: NSSize) -> NSWindow {
        let window = NSWindow(contentRect: NSRect(origin: .zero, size: size),
                              styleMask: [.titled, .closable, .resizable], backing: .buffered, defer: false)
        window.appearance = NSAppearance(named: UserDefaults.standard.bool(forKey: "SbuDiskSnapshotDark") ? .darkAqua : .aqua)
        window.contentView = NSHostingView(rootView: view.environment(\.sbuAccent, .docs))
        window.setContentSize(size)
        window.isReleasedWhenClosed = false
        // Behind everything else: laid out and drawn, never in the way on a shared Mac.
        window.orderBack(nil)
        return window
    }

    private static func save(_ window: NSWindow, _ url: URL) {
        guard let view = window.contentView?.superview, let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return }
        view.cacheDisplay(in: view.bounds, to: rep)
        try? rep.representation(using: .png, properties: [:])?.write(to: url)
    }
}
#endif
