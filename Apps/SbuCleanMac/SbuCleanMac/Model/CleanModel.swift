import Foundation
import Observation

/// The app's state: the sources, the scan, the groups, the marks and the removal.
///
/// The scan finds pairs once. Groups come from the pairs, the level and the time gap; marks come
/// from the groups, the rules and what the user changed by hand. Changing any of them never scans again.
@Observable
final class CleanModel {
    // MARK: - What is saved

    private(set) var sources: [Source]
    var level: Double {
        didSet { settingsChanged(regroups: true) }
    }
    var gap: TimeGap {
        didSet { settingsChanged(regroups: true) }
    }
    var rules: [RuleSetting] {
        didSet { settingsChanged(regroups: false) }
    }
    var formats: Formats {
        didSet { save() }
    }

    // MARK: - The session

    private(set) var phase = ScanPhase.idle
    private(set) var readCount = 0
    private(set) var totalCount = 0
    /// Items found per source in the last scan.
    private(set) var counts: [UUID: Int] = [:]
    /// Folder sources whose bookmark no longer opens.
    private(set) var missingSources: Set<UUID> = []
    private(set) var items: [String: PhotoItem] = [:]
    private(set) var groups: [MatchGroup] = []
    private(set) var marked: Set<String> = []
    private(set) var markState: MarkState
    private(set) var libraryAccess: LibraryAccess
    /// Set when a mark is refused, for the sentence that says why.
    var refusal: MarkRefusal?
    /// The bytes freed by the removals of this session, shown after one until the marks change.
    private(set) var freedBytes: Int64 = 0
    private(set) var showsFreed = false
    private(set) var lastReport: RemovalReport?
    private(set) var isRemoving = false
    /// The Closure, once per removal.
    var isClosing = false
    /// The folder panel, opened from the screen or from the File menu.
    var isChoosingFolder = false

    private var pairs: [MatchPair] = []
    private var groupIndex: [String: Int] = [:]
    private var folders: [UUID: URL] = [:]
    private var scanTask: Task<Void, Never>?
    private var control = ScanControl()

    private let library: any PhotoLibraryReading
    private let describer: any ImageDescribing
    private let trash: any FileTrashing
    private let bookmarks: any BookmarkKeeping
    private let store: StateStore
    let cache: AnalysisStore?

    init(
        library: any PhotoLibraryReading = PhotoKitLibrary(),
        describer: any ImageDescribing = VisionDescriber(),
        trash: any FileTrashing = SystemTrash(),
        bookmarks: any BookmarkKeeping = SecurityScopedBookmarks(),
        store: StateStore = StateStore(),
        cache: AnalysisStore? = AnalysisStore()
    ) {
        self.library = library
        self.describer = describer
        self.trash = trash
        self.bookmarks = bookmarks
        self.store = store
        self.cache = cache

        let saved = store.load()
        sources = saved.sources
        level = saved.level
        gap = saved.gap
        rules = saved.rules
        formats = saved.formats
        markState = MarkState(locked: saved.locked)
        libraryAccess = library.access()
        for source in sources where source.kind == .folder {
            if let url = source.bookmark.flatMap(bookmarks.open) {
                folders[source.id] = url
            } else {
                missingSources.insert(source.id)
            }
        }
    }

    // MARK: - Derived

    var isScanning: Bool {
        phase == .scanning || phase == .paused
    }

    /// Whether there is a source a scan could read.
    var canScan: Bool {
        !isScanning && sources.contains { !missingSources.contains($0.id) }
    }

    var hasLibrarySource: Bool {
        sources.contains { $0.kind == .photosLibrary }
    }

    /// The bytes of everything marked: the space you can free.
    var freeableBytes: Int64 {
        marked.reduce(0) { $0 + (items[$1]?.byteSize ?? 0) }
    }

    /// The marked items, in the order of their groups.
    var markedItems: [PhotoItem] {
        groups.flatMap(\.members).filter(marked.contains).compactMap { items[$0] }
    }

    func groups(of kind: MatchKind?) -> [MatchGroup] {
        kind.map { kind in groups.filter { $0.kind == kind } } ?? groups
    }

    func group(containing id: String) -> MatchGroup? {
        groupIndex[id].map { groups[$0] }
    }

    func isLocked(_ id: String) -> Bool {
        markState.locked.contains(id)
    }

    // MARK: - Sources

    /// Adds a folder or volume the user chose or dropped. Files and folders already listed are ignored.
    func addFolder(_ url: URL) {
        let path = url.path(percentEncoded: false)
        guard (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true,
              !sources.contains(where: { $0.kind == .folder && $0.path == path }) else { return }

        let source = Source(kind: .folder, bookmark: try? bookmarks.bookmark(for: url), name: FileManager.default.displayName(atPath: path), path: path)
        folders[source.id] = url
        sources.append(source)
        save()
    }

    /// Points a source that was not found to the folder the user chose again.
    func relocate(_ id: UUID, to url: URL) {
        guard let index = sources.firstIndex(where: { $0.id == id }) else { return }

        let path = url.path(percentEncoded: false)
        sources[index].bookmark = try? bookmarks.bookmark(for: url)
        sources[index].name = FileManager.default.displayName(atPath: path)
        sources[index].path = path
        folders[id] = url
        missingSources.remove(id)
        save()
    }

    /// Adds the Photos library, asking the system permission the first time.
    func addLibrary() async {
        guard !hasLibrarySource else { return }

        if libraryAccess == .notAsked {
            libraryAccess = await library.requestAccess()
        }
        guard libraryAccess == .allowed else { return }

        sources.append(Source(kind: .photosLibrary, name: String(localized: "Libreria Foto"), path: ""))
        save()
    }

    /// Reads the permission again: the user may have changed it in System Settings meanwhile.
    func refreshLibraryAccess() {
        libraryAccess = library.access()
    }

    /// Takes a source off the list, with what the last scan found in it.
    func removeSource(_ id: UUID) {
        if let url = folders.removeValue(forKey: id) {
            bookmarks.close(url)
        }
        sources.removeAll { $0.id == id }
        missingSources.remove(id)
        counts[id] = nil
        forget(Set(items.values.filter { $0.sourceID == id }.map(\.id)))
        save()
    }

    // MARK: - Scan

    func startScan() {
        guard canScan else { return }

        scanTask = Task { await scan() }
    }

    /// Reads the sources and fills the groups while it runs. Returns when finished or cancelled.
    func scan() async {
        guard canScan else { return }

        items = [:]
        pairs = []
        counts = [:]
        readCount = 0
        totalCount = 0
        showsFreed = false
        lastReport = nil
        regroup()
        phase = .scanning
        control = ScanControl()

        let scanSources: [ScanSource] = sources.compactMap { source in
            switch source.kind {
            case .folder: folders[source.id].map { .folder($0, id: source.id) }
            case .photosLibrary: libraryAccess == .allowed ? .library(id: source.id) : nil
            }
        }
        let engine = ScanEngine(describer: describer, library: library, cache: cache, formats: formats)
        let clock = ContinuousClock()
        var lastRegroup = clock.now
        var hasNewPairs = false
        for await event in engine.events(for: scanSources, control: control) {
            switch event {
            case .listed(let found):
                items = Dictionary(found.map { ($0.id, $0) }) { first, _ in first }
                totalCount = found.count
                counts = Dictionary(grouping: found, by: \.sourceID).mapValues(\.count)
            case .pairs(let found):
                pairs += found
                hasNewPairs = hasNewPairs || !found.isEmpty
            case .read(let item, let found):
                items[item.id] = item
                readCount += 1
                pairs += found
                hasNewPairs = hasNewPairs || !found.isEmpty
            }
            // Results while it runs, without regrouping at every photo.
            if hasNewPairs, clock.now - lastRegroup > .milliseconds(300) {
                regroup()
                lastRegroup = clock.now
                hasNewPairs = false
            }
        }
        regroup()
        phase = .done
    }

    func pauseScan() {
        guard phase == .scanning else { return }

        phase = .paused
        Task { await control.setPaused(true) }
    }

    func resumeScan() {
        guard phase == .paused else { return }

        phase = .scanning
        Task { await control.setPaused(false) }
    }

    /// Stops the scan; the groups found so far stay.
    func cancelScan() {
        guard isScanning else { return }

        Task { await control.setPaused(false) }
        scanTask?.cancel()
    }

    // MARK: - Marks

    /// Marks or unmarks one photo by hand. `false`, with `refusal` set, when it cannot be marked.
    @discardableResult
    func setMarked(_ isMarked: Bool, _ id: String) -> Bool {
        guard let group = group(containing: id) else { return false }
        guard markState.setMarked(isMarked, id, in: group, items: items, rules: rules) else {
            refusal = isLocked(id) ? .locked : .lastOfGroup
            return false
        }
        refusal = nil
        showsFreed = false
        remark()
        return true
    }

    @discardableResult
    func toggleMark(_ id: String) -> Bool {
        setMarked(!marked.contains(id), id)
    }

    func setLocked(_ isLocked: Bool, _ id: String) {
        markState.setLocked(isLocked, id)
        refusal = nil
        remark()
        save()
    }

    func markAutomatically() {
        markState.markAutomatically()
        showsFreed = false
        remark()
    }

    func clearMarks() {
        markState.clear()
        showsFreed = false
        remark()
    }

    /// Puts a ready order of the rules in place.
    func apply(_ preset: RulePreset) {
        rules = preset.rules
    }

    // MARK: - Removal

    /// Moves what is marked to the Trash or, for the library, to Recently Deleted.
    func removeMarked() async {
        guard !marked.isEmpty, !isRemoving else { return }

        isRemoving = true
        let report = await Remover(files: trash, library: library).remove(marked, groups: groups, items: items)
        isRemoving = false

        let missing = report.skipped.filter { $0.reason == .missing }.map(\.item.id)
        forget(Set(report.removed.map(\.id)).union(missing))
        lastReport = report
        freedBytes += report.freedBytes
        if !report.removed.isEmpty {
            showsFreed = true
            isClosing = true
        }
    }

    // MARK: - Private

    /// Drops items that are gone from the results, and regroups what is left.
    private func forget(_ ids: Set<String>) {
        guard !ids.isEmpty else { return }

        items = items.filter { !ids.contains($0.key) }
        pairs.removeAll { ids.contains($0.first) || ids.contains($0.second) }
        markState.forget(ids)
        counts = Dictionary(grouping: items.values, by: \.sourceID).mapValues(\.count)
        regroup()
    }

    private func regroup() {
        groups = Regrouper.groups(items: Array(items.values), pairs: pairs, level: level, gap: gap)
        groupIndex = [:]
        for (index, group) in groups.enumerated() {
            for id in group.members {
                groupIndex[id] = index
            }
        }
        remark()
    }

    private func remark() {
        marked = markState.marked(in: groups, items: items, rules: rules)
    }

    private func settingsChanged(regroups: Bool) {
        showsFreed = false
        if regroups {
            regroup()
        } else {
            remark()
        }
        save()
    }

    private func save() {
        var state = SavedState()
        state.sources = sources
        state.rules = rules
        state.locked = markState.locked
        state.level = level
        state.gap = gap
        state.formats = formats
        store.save(state)
    }
}
