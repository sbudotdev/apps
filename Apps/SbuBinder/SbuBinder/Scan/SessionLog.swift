/// The copies saved in one scanner session, latest first: the counter, the list under the camera and
/// what "Annulla" takes back.
nonisolated struct SessionLog: Sendable, Hashable {
    /// One kind of copy saved in the session and how many times.
    struct Row: Sendable, Hashable, Identifiable {
        var id: CopyKey { copy }
        let copy: CopyKey
        let quantity: Int
    }

    private(set) var saves: [CopyKey] = []

    var count: Int { saves.count }
    var latest: CopyKey? { saves.first }

    /// One row per copy, the most recently saved first.
    var rows: [Row] {
        var order: [CopyKey] = []
        var counts: [CopyKey: Int] = [:]
        for copy in saves {
            if counts[copy] == nil { order.append(copy) }
            counts[copy, default: 0] += 1
        }
        return order.map { Row(copy: $0, quantity: counts[$0, default: 0]) }
    }

    mutating func add(_ copy: CopyKey) {
        saves.insert(copy, at: 0)
    }

    /// Takes back the most recent save of this copy; `false` when the session has none.
    @discardableResult
    mutating func removeOne(_ copy: CopyKey) -> Bool {
        guard let index = saves.firstIndex(of: copy) else { return false }
        saves.remove(at: index)
        return true
    }

    /// The latest save was this copy after all: its finish changed once it was in.
    mutating func replaceLatest(with copy: CopyKey) {
        guard !saves.isEmpty else { return }
        saves[0] = copy
    }
}
