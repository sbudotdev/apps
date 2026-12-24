import Foundation
import Testing
@testable import SbuClean

struct AutoMarkTests {
    /// Every order of the seven rules.
    static func permutations(_ rules: [MarkRule]) -> [[MarkRule]] {
        guard rules.count > 1 else { return [rules] }

        return rules.indices.flatMap { index -> [[MarkRule]] in
            var rest = rules
            let first = rest.remove(at: index)
            return permutations(rest).map { [first] + $0 }
        }
    }

    @Test func everyOrderKeepsTheWinnerOfItsFirstRule() throws {
        let orders = Self.permutations(MarkRule.allCases)
        #expect(orders.count == 5040)
        for order in orders {
            let keeper = AutoMark.keeper(among: MarkRuleTests.group, rules: order.map { RuleSetting(rule: $0) })
            #expect(keeper == MarkRuleTests.winners[order[0]]?.id, "order \(order)")
        }
    }

    @Test func everyOrderSkipsTheRulesSwitchedOff() throws {
        for order in Self.permutations(MarkRule.allCases) {
            var rules = order.map { RuleSetting(rule: $0) }
            rules[0].isOn = false
            rules[1].isOn = false
            #expect(AutoMark.keeper(among: MarkRuleTests.group, rules: rules) == MarkRuleTests.winners[order[2]]?.id, "order \(order)")
        }
    }

    nonisolated static let twoRules = MarkRule.allCases.flatMap { first in MarkRule.allCases.filter { $0 != first }.map { [first, $0] } }

    @Test(arguments: twoRules)
    func aTieGoesToTheNextRule(rules: [MarkRule]) throws {
        let (first, second) = (rules[0], rules[1])
        // Without the winner of the first rule, the rest are tied on it.
        let group = MarkRuleTests.group.filter { $0.id != MarkRuleTests.winners[first]?.id }
        let keeper = AutoMark.keeper(among: group, rules: [RuleSetting(rule: first), RuleSetting(rule: second)])
        #expect(keeper == MarkRuleTests.winners[second]?.id)
    }

    @Test(arguments: [[], RulePreset.best.rules, RulePreset.originals.rules, RulePreset.best.rules.map { RuleSetting(rule: $0.rule, isOn: false) }])
    func aFullTieKeepsTheFirstOfTheGroup(rules: [RuleSetting]) {
        let group = [photo("b"), photo("a"), photo("c")]
        #expect(AutoMark.keeper(among: group, rules: rules) == "b")
    }

    @Test func anEmptyGroupHasNoKeeper() {
        #expect(AutoMark.keeper(among: [], rules: RulePreset.best.rules) == nil)
    }

    @Test func marksEverythingButTheKeeper() {
        let items = [photo("small", width: 10), photo("big", width: 4000), photo("medium", width: 500)]
        let group = MatchGroup(kind: .similar, members: items.map(\.id))
        let marks = AutoMark.marks(for: group, items: TestData.dictionary(items), rules: RulePreset.best.rules, locked: [])
        #expect(marks == ["small", "medium"])
    }

    @Test func aLockedPhotoStaysAndTheOthersGo() {
        let items = [photo("small", width: 10), photo("big", width: 4000), photo("medium", width: 500)]
        let group = MatchGroup(kind: .similar, members: items.map(\.id))
        let marks = AutoMark.marks(for: group, items: TestData.dictionary(items), rules: RulePreset.best.rules, locked: ["small"])
        #expect(marks == ["big", "medium"])
    }

    @Test func aGroupOfLockedPhotosHasNoMarks() {
        let items = [photo("a"), photo("b")]
        let group = MatchGroup(kind: .identical, members: ["a", "b"])
        #expect(AutoMark.marks(for: group, items: TestData.dictionary(items), rules: RulePreset.best.rules, locked: ["a", "b"]).isEmpty)
    }

    @Test func theOriginalsPresetKeepsTheNameWithoutNumber() {
        // The copy is bigger, as a re-saved file can be: the best-picture order would keep it.
        let items = [photo("copy", name: "IMG_1 (1).jpg", bytes: 2000), photo("original", name: "IMG_1.jpg", bytes: 1000)]
        #expect(AutoMark.keeper(among: items, rules: RulePreset.originals.rules) == "original")
        #expect(AutoMark.keeper(among: items, rules: RulePreset.best.rules) == "copy")
    }

    @Test(arguments: RulePreset.allCases)
    func aPresetHasEveryRuleOnce(preset: RulePreset) {
        let rules = Set(preset.rules.map(\.rule))
        #expect(rules == Set(MarkRule.allCases))
        #expect(preset.rules.count == MarkRule.allCases.count)
        #expect(preset.rules.allSatisfy { $0.isOn })
        #expect(RulePreset.matching(preset.rules) == preset)
    }
}
