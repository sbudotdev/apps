/// A rule in the list: its place is its priority, and it can be switched off.
nonisolated struct RuleSetting: Codable, Hashable, Identifiable, Sendable {
    var rule: MarkRule
    var isOn = true

    var id: String {
        rule.rawValue
    }
}
