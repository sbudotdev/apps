import AppKit
import SbuKit
import SwiftUI
import Testing
@testable import SbuClean

/// Every screen as a PNG, light and dark, drawn off screen: no window shows on the Mac and no
/// Screen Recording permission is needed. Off unless asked for; the language is the test's:
/// `TEST_RUNNER_SBU_SHOTS=1 xcodebuild test … -testLanguage it -only-testing:SbuCleanMacTests/ScreenshotTests`
/// The files land in the app's sandbox, in `tmp/shots-<language>`; the test prints the folder.
@MainActor
@Suite(.enabled(if: ProcessInfo.processInfo.environment["SBU_SHOTS"] != nil))
struct ScreenshotTests {
    private let language = Locale.preferredLanguages.first?.prefix(2).description ?? "it"
    private let folder: URL
    private let photos: URL
    private let store: StateStore
    private let trash: FakeTrash

    init() throws {
        folder = URL.temporaryDirectory.appending(path: "shots-\(language)", directoryHint: .isDirectory)
        try? FileManager.default.removeItem(at: folder)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        photos = try DemoFolder.make(named: "Vacanze 2024")
        store = StateStore(directory: try TestData.folder())
        trash = FakeTrash(folder: try TestData.folder())
    }

    private func model(library: FakeLibrary = FakeLibrary()) -> CleanModel {
        CleanModel(library: library, describer: VisionDescriber(), trash: trash, bookmarks: FakeBookmarks(), store: store, cache: nil)
    }

    /// Draws a view in a window that is never put on screen, in light and in dark.
    private func shoot(_ name: String, size: CGSize = CGSize(width: 1040, height: 720), wait: Duration = .milliseconds(900), @ViewBuilder _ view: () -> some View) async {
        for (suffix, appearance) in [("light", NSAppearance.Name.aqua), ("dark", .darkAqua)] {
            let controller = NSHostingController(rootView: view().environment(\.sbuAccent, .clean))
            controller.sceneBridgingOptions = [.title, .toolbars]
            let window = NSWindow(contentRect: NSRect(origin: NSPoint(x: -20000, y: -20000), size: size), styleMask: [.titled, .closable, .resizable], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.appearance = NSAppearance(named: appearance)
            window.contentViewController = controller
            window.setContentSize(size)
            window.layoutIfNeeded()
            // Thumbnails load and the figure snaps to the grid after the first layout.
            try? await Task.sleep(for: wait)
            window.layoutIfNeeded()
            if let view = window.contentView?.superview, let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) {
                view.cacheDisplay(in: view.bounds, to: rep)
                try? rep.representation(using: .png, properties: [:])?.write(to: folder.appending(path: "\(name)-\(suffix).png"))
            }
            window.close()
        }
    }

    @Test func everyScreen() async throws {
        let thumbnails = ThumbnailStore(library: FakeLibrary())

        await shoot("01-sources-empty") {
            RootView().environment(model()).environment(thumbnails)
        }

        let model = model()
        model.addFolder(photos)
        await shoot("02-sources-ready") {
            RootView().environment(model).environment(thumbnails)
        }

        // The search held as soon as it starts, to see it running.
        model.startScan()
        for _ in 0..<2000 where model.phase == .idle {
            try await Task.sleep(for: .milliseconds(1))
        }
        model.pauseScan()
        if model.phase == .paused {
            await shoot("03-sources-searching") {
                RootView().environment(model).environment(thumbnails)
            }
        }
        model.resumeScan()
        for _ in 0..<600 where model.phase != .done {
            try await Task.sleep(for: .milliseconds(50))
        }
        #expect(model.phase == .done)
        #expect(!model.groups.isEmpty)
        print("SHOTS groups:", model.groups.map { "\($0.kind) \($0.members.count)" }, "marked:", model.marked.count)

        await shoot("04-sources-found") {
            RootView().environment(model).environment(thumbnails)
        }
        // The smallest window the app allows.
        let smallest = CGSize(width: SbuTheme.gridCell * 36, height: SbuTheme.gridCell * 24)
        await shoot("04-sources-found-smallest", size: smallest) {
            RootView().environment(model).environment(thumbnails)
        }
        await shoot("05-results-smallest", size: smallest) {
            NavigationStack { ResultsScreen(path: .constant([.results])) }.tint(SbuTheme.ink).environment(model).environment(thumbnails)
        }
        await shoot("05-results") {
            NavigationStack { ResultsScreen(path: .constant([.results])) }.tint(SbuTheme.ink).environment(model).environment(thumbnails)
        }
        if let group = model.groups.first, let keeper = group.members.first(where: { !model.marked.contains($0) }) {
            model.setMarked(true, keeper)
            await shoot("06-results-last-photo") {
                NavigationStack { ResultsScreen(path: .constant([.results])) }.tint(SbuTheme.ink).environment(model).environment(thumbnails)
            }
            model.refusal = nil
            await shoot("07-compare", wait: .milliseconds(1500)) {
                NavigationStack { CompareScreen(groupID: group.id) }.tint(SbuTheme.ink).environment(model).environment(thumbnails)
            }
        }
        await shoot("08-review") {
            NavigationStack { ReviewScreen(onDone: {}) }.tint(SbuTheme.ink).environment(model).environment(thumbnails)
        }
        for tab in ["rules", "formats", "cache", "about"] {
            UserDefaults.standard.set(tab, forKey: "settingsTab")
            await shoot("09-settings-\(tab)", size: CGSize(width: 520, height: 460)) {
                SettingsView().environment(model)
            }
        }
        UserDefaults.standard.removeObject(forKey: "settingsTab")

        // One file changes before the removal, so the note about what stayed shows too.
        if let changed = model.markedItems.first?.fileURL {
            try Data(repeating: 1, count: 32).write(to: changed)
        }
        await model.removeMarked()
        await shoot("10-sources-closure", wait: .milliseconds(300)) {
            RootView().environment(model).environment(thumbnails)
        }
        model.isClosing = false
        await shoot("11-sources-freed") {
            RootView().environment(model).environment(thumbnails)
        }

        let denied = self.model(library: FakeLibrary(access: .denied))
        await denied.addLibrary()
        try FileManager.default.removeItem(at: photos)
        let missing = self.model(library: FakeLibrary(access: .denied))
        await missing.addLibrary()
        await shoot("12-sources-missing-and-denied") {
            RootView().environment(missing).environment(thumbnails)
        }
        print("SHOTS folder:", folder.path(percentEncoded: false))
    }
}
