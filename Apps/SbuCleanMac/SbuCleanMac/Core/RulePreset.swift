/// A ready order of the rules.
nonisolated enum RulePreset: String, CaseIterable, Identifiable, Sendable {
    /// The best picture: more pixels, bigger file, RAW.
    case best
    /// The original of its copies: the clean name, the oldest.
    case originals

    var id: String {
        rawValue
    }

    var rules: [RuleSetting] {
        let order: [MarkRule] = switch self {
        case .best: [.highestResolution, .largestFile, .rawOverJPEG, .oldest, .cleanName, .favoriteOrEdited, .sharpest]
        case .originals: [.cleanName, .oldest, .rawOverJPEG, .favoriteOrEdited, .highestResolution, .largestFile, .sharpest]
        }
        return order.map { RuleSetting(rule: $0) }
    }

    /// The preset whose rules these are, all switched on; `nil` for an order of the user's.
    static func matching(_ rules: [RuleSetting]) -> RulePreset? {
        allCases.first { $0.rules == rules }
    }
}
