import Foundation

/// One item of a scanned tree. A folder's size is the sum of its children, so the arcs of the map
/// always fill their parent's. Children are kept sorted by size, largest first.
nonisolated struct DiskNode: Sendable, Identifiable {
    enum Kind: UInt8, Sendable {
        case file
        case folder
        /// A folder the Finder shows as one item (an app, a photo library): one segment, can be opened.
        case package
        /// A folder the system refused to list: its size is unknown.
        case unreadable
        /// Counted with its own size, never followed.
        case symbolicLink
        /// What the volume says is used beyond the sizes read. Not a file: never collected.
        case hiddenSpace
    }

    /// Unique in one scan; the root is 0.
    let id: UInt32
    var name: String
    /// Allocated bytes on disk.
    var size: Int64
    var kind: Kind
    /// A dot file or an item the Finder hides.
    var isHidden = false
    var children: [DiskNode] = []

    /// Whether the map and the list can go inside.
    var canBeEntered: Bool {
        kind == .folder || kind == .package
    }

    /// The nodes from this one down to the last of `ids`, which starts with this node's id.
    /// `nil` when the path does not exist in the tree.
    func chain(_ ids: [UInt32]) -> [DiskNode]? {
        guard ids.first == id else { return nil }
        var chain = [self]
        for next in ids.dropFirst() {
            guard let child = chain[chain.count - 1].children.first(where: { $0.id == next }) else { return nil }
            chain.append(child)
        }
        return chain
    }

    /// How many items the tree holds, this one included.
    var itemCount: Int {
        children.reduce(1) { $0 + $1.itemCount }
    }

    /// This root with one more child for the space the volume uses beyond what was read.
    /// - Parameters:
    ///   - used: The bytes the volume reports as used.
    ///   - id: The id of the new node, free in this tree.
    ///   - name: Its name in the list, already localized.
    func addingHiddenSpace(used: Int64, id: UInt32, name: String) -> DiskNode {
        let missing = used - size
        guard missing >= Self.hiddenSpaceMinimum else { return self }
        var root = self
        root.size = used
        let node = DiskNode(id: id, name: name, size: missing, kind: .hiddenSpace)
        let index = root.children.firstIndex { $0.size < missing } ?? root.children.count
        root.children.insert(node, at: index)
        return root
    }

    /// Under this the difference is rounding between the file system's counters, not hidden space.
    static let hiddenSpaceMinimum: Int64 = 1_000_000
}
