/// Picks the photo to keep in a group by the rules, in order.
///
/// A cascade: the first rule keeps its winners, the tied ones go to the next rule, until one is
/// left. When the rules run out, the first of the group in its own order stays.
nonisolated enum AutoMark {
    /// The identifier of the item to keep; `nil` for an empty group.
    static func keeper(among items: [PhotoItem], rules: [RuleSetting]) -> String? {
        var candidates = items
        for setting in rules where setting.isOn && candidates.count > 1 {
            candidates = setting.rule.winners(among: candidates)
        }
        return candidates.first?.id
    }

    /// What to remove from a group: everything but the keeper, never a locked photo.
    ///
    /// When the group has locked photos, they are the ones that stay, and every other goes.
    static func marks(for group: MatchGroup, items: [String: PhotoItem], rules: [RuleSetting], locked: Set<String>) -> Set<String> {
        let members = group.members.compactMap { items[$0] }
        let unlocked = members.filter { !locked.contains($0.id) }
        guard unlocked.count == members.count else { return Set(unlocked.map(\.id)) }
        guard let keeper = keeper(among: members, rules: rules) else { return [] }

        return Set(members.map(\.id)).subtracting([keeper])
    }
}
