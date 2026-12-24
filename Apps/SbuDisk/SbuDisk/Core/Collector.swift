import Foundation

/// What the user put aside to remove. Nothing here touches the disk: the tree stays as scanned, and
/// the collector says which items are out of the map and how much smaller their folders look.
nonisolated struct Collector: Sendable {
    struct Item: Sendable, Identifiable, Equatable {
        let id: UInt32
        /// The ids from the root of the scan down to the item.
        let path: [UInt32]
        let name: String
        let url: URL
        let size: Int64
        /// Why the last attempt to move it to the Trash failed, already localized.
        var failure: String?

        /// The folder the item is in, for the list.
        var folder: String {
            let path = url.deletingLastPathComponent().path(percentEncoded: false)
            return path.count > 1 && path.hasSuffix("/") ? String(path.dropLast()) : path
        }
    }

    /// The items waiting, in the order they were put aside.
    private(set) var items: [Item] = []
    /// Items out of the map: waiting here, or already in the Trash.
    private(set) var hidden: Set<UInt32> = []
    /// Bytes to take off each folder that holds something hidden.
    private(set) var deductions: [UInt32: Int64] = [:]

    var totalSize: Int64 {
        items.reduce(0) { $0 + $1.size }
    }

    /// The size of a node as the map shows it: without what was put aside inside it.
    func size(of node: DiskNode) -> Int64 {
        node.size - (deductions[node.id] ?? 0)
    }

    /// The children of a node still in the map, largest first.
    func children(of node: DiskNode) -> [DiskNode] {
        // Nothing hidden inside: the scan's own order holds, and a huge folder costs nothing.
        guard deductions[node.id] != nil else { return node.children }
        return node.children
            .filter { !hidden.contains($0.id) }
            .sorted { size(of: $0) > size(of: $1) }
    }

    /// Puts aside the last node of `chain`, which starts at the root of the scan.
    /// Items already collected inside it are absorbed: the folder counts once.
    mutating func collect(_ chain: [DiskNode], rootURL: URL) {
        guard chain.count > 1, let node = chain.last, !chain.contains(where: { hidden.contains($0.id) }) else { return }
        let path = chain.map(\.id)
        for item in items where item.path.starts(with: path) {
            putBack(item.id)
        }
        let size = size(of: node)
        let url = chain.dropFirst().reduce(rootURL) { $0.appending(path: $1.name) }
        items.append(Item(id: node.id, path: path, name: node.name, url: url, size: size))
        hidden.insert(node.id)
        for ancestor in path.dropLast() {
            deductions[ancestor, default: 0] += size
        }
    }

    /// Puts an item back in the map: sizes return to what they were.
    mutating func putBack(_ id: UInt32) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        let item = items.remove(at: index)
        hidden.remove(id)
        for ancestor in item.path.dropLast() {
            let left = (deductions[ancestor] ?? 0) - item.size
            deductions[ancestor] = left > 0 ? left : nil
        }
    }

    /// The item went to the Trash: it leaves the list and stays out of the map.
    mutating func markRemoved(_ id: UInt32) {
        items.removeAll { $0.id == id }
    }

    /// The item could not be moved: it stays in the list with the reason.
    mutating func markFailed(_ id: UInt32, reason: String) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        items[index].failure = reason
    }
}
