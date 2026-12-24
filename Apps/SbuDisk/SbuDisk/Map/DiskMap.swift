import Foundation
import Observation

/// One scanned tree on screen: where the user is in it, what is selected, what was put aside.
@Observable
final class DiskMap: Identifiable {
    /// Rings drawn outside the current folder.
    static let depth = 5
    /// Half a degree: about a point of arc on the first ring of a small window.
    static let minArc = 1.0 / 720

    let rootURL: URL
    let unreadableCount: Int
    let settings: DiskSettings
    private let policy: CollectPolicy
    private let trasher: any FileTrashing

    /// The folders from the root of the scan to the one at the centre of the map.
    private(set) var chain: [DiskNode]
    /// The contents of the current folder, largest first.
    private(set) var items: [DiskNode] = []
    private(set) var segments: [SunburstSegment] = []
    private(set) var collector = Collector()
    private(set) var isTrashing = false
    /// The item selected in the list and in the map.
    var selection: UInt32?
    /// The segment under the pointer.
    var hoveredSegment: Int?
    /// The file Quick Look is showing.
    var previewURL: URL?

    nonisolated var id: URL { rootURL }

    init(result: ScanResult, rootURL: URL, settings: DiskSettings, policy: CollectPolicy, trasher: any FileTrashing) {
        self.rootURL = rootURL
        unreadableCount = result.unreadableCount
        self.settings = settings
        self.policy = policy
        self.trasher = trasher
        chain = [result.root]
        refresh()
    }

    var current: DiskNode { chain[chain.count - 1] }

    var currentSize: Int64 { collector.size(of: current) }

    func size(of node: DiskNode) -> Int64 { collector.size(of: node) }

    /// The share of the current folder a child takes, 0 to 1.
    func share(of node: DiskNode) -> Double {
        currentSize > 0 ? Double(size(of: node)) / Double(currentSize) : 0
    }

    /// Whether the current folder needs the sentence about what could not be read.
    var showsAccessNotice: Bool {
        items.contains { $0.kind == .hiddenSpace || $0.kind == .unreadable } || (chain.count == 1 && unreadableCount > 0)
    }

    /// The child of the current folder that holds the segment under the pointer.
    var hoveredChild: UInt32? {
        hoveredSegment.flatMap { SunburstLayout.path(to: $0, in: segments).first }
    }

    // MARK: Moving around

    /// Goes into the item at `path`, ids from a child of the current folder down. A file is selected
    /// in its folder instead.
    func enter(_ path: [UInt32]) {
        guard var target = current.chain([current.id] + path) else { return }
        var selected: UInt32?
        while target.count > 1, let last = target.last, !last.canBeEntered {
            selected = last.id
            target.removeLast()
        }
        chain += target.dropFirst()
        selection = selected
        refresh()
    }

    func goUp() {
        guard chain.count > 1 else { return }
        selection = chain.removeLast().id
        refresh()
    }

    /// Goes back to the folder at `level` of the breadcrumb; 0 is the root.
    func go(toLevel level: Int) {
        guard level < chain.count - 1 else { return }
        selection = chain[level + 1].id
        chain.removeSubrange((level + 1)...)
        refresh()
    }

    /// Space: Quick Look on the selected item.
    func previewSelection() {
        previewURL = selection.flatMap { url(of: [$0]) }
    }

    // MARK: Collecting

    /// The file URL of the item at `path` under the current folder.
    func url(of path: [UInt32]) -> URL? {
        guard let target = current.chain([current.id] + path) else { return nil }
        return (chain + target.dropFirst()).dropFirst().reduce(rootURL) { $0.appending(path: $1.name) }
    }

    func canCollect(_ path: [UInt32]) -> Bool {
        guard let node = current.chain([current.id] + path)?.last, let url = url(of: path) else { return false }
        return policy.canCollect(path: url.path(percentEncoded: false), kind: node.kind)
    }

    /// Puts aside the item at `path` under the current folder. Nothing changes on disk.
    func collect(_ path: [UInt32]) {
        guard canCollect(path), let target = current.chain([current.id] + path) else { return }
        // The row that takes its place stays selected, so Command-Delete can go on down the list.
        if path.count == 1, selection == path[0], let index = items.firstIndex(where: { $0.id == path[0] }) {
            selection = items.indices.contains(index + 1) ? items[index + 1].id : nil
        }
        collector.collect(chain + target.dropFirst(), rootURL: rootURL)
        refresh()
    }

    /// Command-Delete: puts aside the selected item.
    func collectSelection() {
        if let selection { collect([selection]) }
    }

    var canCollectSelection: Bool {
        selection.map { canCollect([$0]) } ?? false
    }

    func putBack(_ id: UInt32) {
        collector.putBack(id)
        refresh()
    }

    /// Moves everything collected to the Trash, off the main actor.
    func moveToTrash() async -> TrashReport {
        guard !isTrashing else { return TrashReport() }
        isTrashing = true
        defer { isTrashing = false }
        var report = TrashReport()
        for (item, outcome) in await Self.trash(collector.items, with: trasher) {
            switch outcome {
            case .moved:
                report.movedCount += 1
                report.movedSize += item.size
                collector.markRemoved(item.id)
            case .missing:
                report.missingCount += 1
                collector.markRemoved(item.id)
            case .failed(let reason):
                report.failedCount += 1
                collector.markFailed(item.id, reason: reason)
            }
        }
        refresh()
        return report
    }

    private enum TrashOutcome: Sendable {
        case moved
        case missing
        case failed(String)
    }

    @concurrent
    private nonisolated static func trash(_ items: [Collector.Item], with trasher: any FileTrashing) async -> [(Collector.Item, TrashOutcome)] {
        items.map { item in
            do {
                try trasher.trash(item.url)
                return (item, .moved)
            } catch let error as CocoaError where error.code == .fileNoSuchFile {
                return (item, .missing)
            } catch {
                return (item, .failed(error.localizedDescription))
            }
        }
    }

    /// Recomputes the list and the map after a move, a collection or a setting.
    func refresh() {
        let children = collector.children(of: current)
        items = settings.showsHidden ? children : children.filter { !$0.isHidden }
        segments = SunburstLayout.segments(for: current, depth: Self.depth, minArc: Self.minArc, collector: collector)
        hoveredSegment = nil
    }
}

extension DiskMap: Hashable {
    nonisolated static func == (lhs: DiskMap, rhs: DiskMap) -> Bool { lhs === rhs }

    nonisolated func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(self))
    }
}
