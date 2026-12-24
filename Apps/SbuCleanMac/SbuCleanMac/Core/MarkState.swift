/// What the user decided about the marks: Auto Mark on or off, the changes made by hand, the locks.
///
/// The marks themselves are always worked out from this and the groups, so a new grouping or a
/// new order of the rules re-marks at once. A group never loses its last photo, and a locked
/// photo is never marked.
nonisolated struct MarkState: Equatable, Sendable {
    var isAutoOn = true
    /// Marks set or taken away by hand, by item.
    private(set) var overrides: [String: Bool] = [:]
    private(set) var locked: Set<String> = []

    init(isAutoOn: Bool = true, locked: Set<String> = []) {
        self.isAutoOn = isAutoOn
        self.locked = locked
    }

    /// Everything marked for removal in the groups.
    func marked(in groups: [MatchGroup], items: [String: PhotoItem], rules: [RuleSetting]) -> Set<String> {
        var all: Set<String> = []
        for group in groups {
            all.formUnion(marked(in: group, items: items, rules: rules))
        }
        return all
    }

    /// What is marked in one group: Auto Mark first, then the changes by hand that still hold.
    func marked(in group: MatchGroup, items: [String: PhotoItem], rules: [RuleSetting]) -> Set<String> {
        var marks = isAutoOn ? AutoMark.marks(for: group, items: items, rules: rules, locked: locked) : []
        // What was unmarked by hand first, then what was marked, in the group's order: the same
        // choices always give the same marks, and a mark never takes the last photo.
        for id in group.members where overrides[id] == false {
            marks.remove(id)
        }
        for id in group.members where overrides[id] == true && !locked.contains(id) && marks.union([id]).count < group.members.count {
            marks.insert(id)
        }
        return marks
    }

    /// Marks or unmarks one photo by hand. Returns `false`, changing nothing, when the photo is
    /// locked or is the last one of its group left.
    @discardableResult
    mutating func setMarked(_ isMarked: Bool, _ id: String, in group: MatchGroup, items: [String: PhotoItem], rules: [RuleSetting]) -> Bool {
        let current = marked(in: group, items: items, rules: rules)
        if isMarked {
            guard !locked.contains(id), current.union([id]).count < group.members.count else { return false }
        }
        overrides[id] = isMarked
        return true
    }

    /// Locks or unlocks a photo; a locked one loses its mark.
    mutating func setLocked(_ isLocked: Bool, _ id: String) {
        if isLocked {
            locked.insert(id)
            overrides[id] = nil
        } else {
            locked.remove(id)
        }
    }

    /// Auto Mark again from the rules alone, forgetting the changes by hand.
    mutating func markAutomatically() {
        isAutoOn = true
        overrides = [:]
    }

    /// No marks at all.
    mutating func clear() {
        isAutoOn = false
        overrides = [:]
    }

    /// Forgets the marks set by hand on items that are gone. Locks stay: a locked photo is
    /// still locked when its folder comes back.
    mutating func forget(_ ids: Set<String>) {
        overrides = overrides.filter { !ids.contains($0.key) }
    }
}
