import Foundation

/// What Sbu Clean remembers between launches. Results live only for the session.
nonisolated struct SavedState: Codable, Equatable, Sendable {
    static let currentVersion = 1

    var version = SavedState.currentVersion
    var sources: [Source] = []
    var rules: [RuleSetting] = RulePreset.best.rules
    var locked: Set<String> = []
    var level = Regrouper.defaultLevel
    var gap = TimeGap()
    var formats = Formats()

    init() {}

    // Every field is optional on disk, so a file written by an older or newer build still opens.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        version = try container.decodeIfPresent(Int.self, forKey: .version) ?? Self.currentVersion
        sources = try container.decodeIfPresent([Source].self, forKey: .sources) ?? []
        rules = Self.complete(try container.decodeIfPresent([RuleSetting].self, forKey: .rules) ?? [])
        locked = try container.decodeIfPresent(Set<String>.self, forKey: .locked) ?? []
        level = try container.decodeIfPresent(Double.self, forKey: .level) ?? Regrouper.defaultLevel
        gap = try container.decodeIfPresent(TimeGap.self, forKey: .gap) ?? TimeGap()
        formats = try container.decodeIfPresent(Formats.self, forKey: .formats) ?? Formats()
    }

    /// The saved order, with any rule it lacks added at the end, each rule once.
    static func complete(_ rules: [RuleSetting]) -> [RuleSetting] {
        var seen: Set<MarkRule> = []
        let saved = rules.filter { seen.insert($0.rule).inserted }
        return saved + RulePreset.best.rules.filter { !seen.contains($0.rule) }
    }
}
