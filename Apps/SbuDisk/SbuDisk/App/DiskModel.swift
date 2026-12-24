import Foundation
import Observation

/// The app's state: the volumes, the scans running and done, the map on screen.
@Observable
final class DiskModel {
    let settings: DiskSettings
    private let scanner: any FileScanning
    private let trasher: any FileTrashing
    private let volumeListing: any VolumeListing
    private let access: any FolderAccess
    private let policy: CollectPolicy

    private(set) var volumes: [VolumeInfo] = []
    /// Folders analysed in this session, newest first: they get a row under the volumes.
    private(set) var folders: [URL] = []
    private(set) var scans: [URL: ScanState] = [:]
    private var maps: [URL: DiskMap] = [:]
    private var tasks: [URL: Task<Void, Never>] = [:]
    /// The map on screen; `nil` on the opening screen.
    var map: DiskMap?
    /// Bytes moved to the Trash in this session.
    private(set) var movedToTrash: Int64 = 0
    /// What the last move to the Trash left behind, for the sheet.
    private(set) var lastReport: TrashReport?
    var showsClosure = false

    init(
        scanner: any FileScanning = FTSScanner(),
        trasher: any FileTrashing = SystemTrasher(),
        volumeListing: any VolumeListing = SystemVolumes(),
        access: any FolderAccess = SandboxFolderAccess(),
        settings: DiskSettings = DiskSettings(),
        policy: CollectPolicy = CollectPolicy(appPath: Bundle.main.bundlePath, homePath: DiskModel.realHome)
    ) {
        self.scanner = scanner
        self.trasher = trasher
        self.volumeListing = volumeListing
        self.access = access
        self.settings = settings
        self.policy = policy
        refreshVolumes()
    }

    /// The user's home: in the sandbox `NSHomeDirectory()` is the app's container.
    nonisolated static var realHome: String {
        getpwuid(getuid()).flatMap { String(validatingCString: $0.pointee.pw_dir) } ?? NSHomeDirectory()
    }

    var startupVolume: VolumeInfo? {
        volumes.first(where: \.isStartup) ?? volumes.first
    }

    func refreshVolumes() {
        let fresh = volumeListing.volumes()
        if fresh != volumes { volumes = fresh }
    }

    func hasMap(for url: URL) -> Bool {
        maps[url] != nil
    }

    func openMap(for url: URL) {
        map = maps[url]
    }

    // MARK: Scanning

    /// Starts reading a volume or a folder. Asks for it in the open panel the first time.
    func analyze(_ target: URL) {
        tasks[target]?.cancel()
        tasks[target] = Task {
            let name = volumes.first { $0.url == target }?.name ?? target.lastPathComponent
            guard let url = await access.access(to: target, named: name) else { return }
            // The panel opens on the volume, but the user may pick another folder: then that is what gets a map.
            guard SandboxFolderAccess.key(for: url) == SandboxFolderAccess.key(for: target) else { return start(folder: url) }
            await scan(url, as: target)
        }
    }

    /// 'Analizza una cartella': any folder from the open panel.
    func analyzeFolder() {
        Task {
            guard let url = await access.pickFolder() else { return }
            start(folder: url)
        }
    }

    /// A folder dropped on the window or on the Dock icon: the drop itself is the permission.
    func analyzeDropped(_ url: URL) {
        guard (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true else { return }
        access.remember(url)
        start(folder: url)
    }

    func cancel(_ target: URL) {
        tasks[target]?.cancel()
        tasks[target] = nil
        scans[target] = hasMap(for: target) ? .done : nil
    }

    private func start(folder url: URL) {
        let target = url.standardizedFileURL
        if let volume = volumes.first(where: { $0.url.standardizedFileURL == target }) {
            return analyze(volume.url)
        }
        if !folders.contains(target) { folders.insert(target, at: 0) }
        tasks[target]?.cancel()
        tasks[target] = Task { await scan(url, as: target) }
    }

    private func scan(_ url: URL, as target: URL) async {
        scans[target] = .scanning(ScanProgress())
        do {
            let result = try await scanner.scan(url) { [weak self] progress in
                Task { @MainActor in self?.report(progress, for: target) }
            }
            try Task.checkCancellation()
            finish(result, url: url, target: target)
        } catch is CancellationError {
            // `cancel` already put the row back.
        } catch {
            scans[target] = .stopped
        }
        refreshVolumes()
    }

    private func report(_ progress: ScanProgress, for target: URL) {
        // A report can land after the end: only a running scan takes it.
        guard case .scanning = scans[target] else { return }
        scans[target] = .scanning(progress)
    }

    private func finish(_ result: ScanResult, url: URL, target: URL) {
        var result = result
        refreshVolumes()
        if let volume = volumes.first(where: { $0.url == target }) {
            result.root.name = volume.name
            result.root = result.root.addingHiddenSpace(
                used: volume.used, id: UInt32(result.itemCount), name: String(localized: "Spazio che non posso leggere")
            )
        }
        let finished = DiskMap(result: result, rootURL: url, settings: settings, policy: policy, trasher: trasher)
        let wasOnScreen = map?.id == maps[target]?.id && map != nil
        maps[target] = finished
        scans[target] = .done
        tasks[target] = nil
        // Opens by itself when the user is waiting for it: on the opening screen, or on the old map of the same folder.
        if map == nil || wasOnScreen { map = finished }
    }

    /// Reads again the folder of the map on screen.
    func analyzeAgain() {
        guard let target = maps.first(where: { $0.value.id == map?.id })?.key else { return }
        if folders.contains(target) {
            start(folder: target)
        } else {
            analyze(target)
        }
    }

    /// Whether the map on screen is being read again.
    var isAnalyzingAgain: Bool {
        guard let target = maps.first(where: { $0.value.id == map?.id })?.key, case .scanning = scans[target] else { return false }
        return true
    }

    // MARK: Removing

    /// Moves what the map on screen collected to the Trash. With nothing left behind, goes back to
    /// the opening screen for the Closure.
    func moveToTrash() async {
        guard let map else { return }
        let report = await map.moveToTrash()
        movedToTrash += report.movedSize
        lastReport = report
        refreshVolumes()
        if report.failedCount == 0, report.movedCount > 0 {
            self.map = nil
            showsClosure = true
        }
    }
}
