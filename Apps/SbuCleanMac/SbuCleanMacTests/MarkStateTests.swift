import Foundation
import Testing
@testable import SbuClean

struct MarkStateTests {
    let items = TestData.dictionary([photo("a", width: 4000), photo("b"), photo("c"), photo("d", width: 4000), photo("e")])
    let groups = [MatchGroup(kind: .similar, members: ["a", "b", "c"]), MatchGroup(kind: .identical, members: ["d", "e"])]
    let rules = RulePreset.best.rules

    @Test func autoMarkIsOnAtFirst() {
        #expect(MarkState().marked(in: groups, items: items, rules: rules) == ["b", "c", "e"])
    }

    @Test func theLastPhotoOfAGroupIsNeverMarked() {
        var state = MarkState()
        let result1 = state.setMarked(true, "a", in: groups[0], items: items, rules: rules)
        #expect(!result1)
        let result2 = state.setMarked(true, "d", in: groups[1], items: items, rules: rules)
        #expect(!result2)
        #expect(state.marked(in: groups, items: items, rules: rules) == ["b", "c", "e"])
    }

    @Test func unmarkingOneLetsAnotherBeMarked() {
        var state = MarkState()
        let result3 = state.setMarked(false, "b", in: groups[0], items: items, rules: rules)
        #expect(result3)
        let result4 = state.setMarked(true, "a", in: groups[0], items: items, rules: rules)
        #expect(result4)
        #expect(state.marked(in: groups[0], items: items, rules: rules) == ["a", "c"])
    }

    /// Whatever the user taps, in whatever order, with or without Auto Mark, every group keeps a photo.
    @Test(arguments: 0..<200)
    func noSequenceOfTapsEmptiesAGroup(seed: UInt64) {
        var generator = SystemRandomNumberGenerator()
        var state = MarkState(isAutoOn: seed.isMultiple(of: 2))
        for _ in 0..<40 {
            let group = groups.randomElement(using: &generator)!
            let id = group.members.randomElement(using: &generator)!
            switch Int.random(in: 0..<10, using: &generator) {
            case 0: state.setLocked(Bool.random(using: &generator), id)
            case 1: state.markAutomatically()
            case 2: state.clear()
            default: state.setMarked(Bool.random(using: &generator), id, in: group, items: items, rules: rules)
            }
            for group in groups {
                let marked = state.marked(in: group, items: items, rules: rules)
                #expect(marked.count < group.members.count)
                #expect(marked.isDisjoint(with: state.locked))
            }
        }
    }

    @Test func aLockedPhotoCannotBeMarkedAndLosesItsMark() {
        var state = MarkState()
        state.setLocked(true, "b")
        let result5 = state.setMarked(true, "b", in: groups[0], items: items, rules: rules)
        #expect(!result5)
        // The locked photo is the one that stays: the others go.
        #expect(state.marked(in: groups[0], items: items, rules: rules) == ["a", "c"])
        state.setLocked(false, "b")
        #expect(state.marked(in: groups[0], items: items, rules: rules) == ["b", "c"])
    }

    @Test func marksByHandSurviveANewGrouping() {
        var state = MarkState()
        state.setMarked(false, "c", in: groups[0], items: items, rules: rules)
        // A stricter level leaves a and c alone in their group: c was unmarked by hand and stays so.
        let regrouped = MatchGroup(kind: .similar, members: ["a", "c"])
        #expect(state.marked(in: regrouped, items: items, rules: rules).isEmpty)
    }

    @Test func aGroupThatShrinksStillKeepsAPhoto() {
        var state = MarkState()
        state.clear()
        state.setMarked(true, "a", in: groups[0], items: items, rules: rules)
        state.setMarked(true, "b", in: groups[0], items: items, rules: rules)
        // The group loses c: a and b were both marked by hand, and one of them must stay.
        let shrunk = MatchGroup(kind: .similar, members: ["a", "b"])
        #expect(state.marked(in: shrunk, items: items, rules: rules) == ["a"])
    }

    @Test func clearRemovesEveryMarkAndAutoBringsThemBack() {
        var state = MarkState()
        state.setMarked(false, "b", in: groups[0], items: items, rules: rules)
        state.clear()
        #expect(state.marked(in: groups, items: items, rules: rules).isEmpty)
        state.markAutomatically()
        #expect(state.marked(in: groups, items: items, rules: rules) == ["b", "c", "e"])
    }

    @Test func changingTheRulesRemarks() {
        let state = MarkState()
        let items = TestData.dictionary([photo("big", bytes: 9000, width: 100), photo("wide", bytes: 10, width: 4000)])
        let group = MatchGroup(kind: .similar, members: ["big", "wide"])
        #expect(state.marked(in: group, items: items, rules: [RuleSetting(rule: .highestResolution), RuleSetting(rule: .largestFile)]) == ["big"])
        #expect(state.marked(in: group, items: items, rules: [RuleSetting(rule: .largestFile), RuleSetting(rule: .highestResolution)]) == ["wide"])
    }
}
