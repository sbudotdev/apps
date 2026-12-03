import Foundation
import Testing
import UIKit
@testable import SbuIntruso

/// The writing rules of the bundled decks (research/niches/impostore.md §8), checked on every file.
struct DeckContentTests {
    /// Case and accents do not make two words different.
    private static func key(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil).trimmingCharacters(in: .whitespaces)
    }

    @Test(arguments: DeckLanguage.allCases)
    func everyCategoryAndQuestionIsWritten(language: DeckLanguage) {
        let library = Library(language: language)
        #expect(library.categories.map(\.id) == Category.bundledIDs)
        #expect(library.questions.count == 100)
    }

    @Test(arguments: DeckLanguage.allCases)
    func everyCategoryHasFiftyWordsAndASymbol(language: DeckLanguage) {
        let library = Library(language: language)
        for category in library.categories {
            #expect(category.words.count == 50, "\(category.id).\(library.language.rawValue)")
            #expect(!category.title.isEmpty)
            #expect(UIImage(systemName: category.symbol) != nil, "\(category.symbol) is not an SF Symbol")
        }
    }

    @Test(arguments: DeckLanguage.allCases)
    func everyWordIsShortAndHasAHintThatDoesNotGiveItAway(language: DeckLanguage) {
        let library = Library(language: language)
        for category in library.categories {
            for entry in category.words {
                let word = Self.key(entry.word)
                let hint = Self.key(entry.hint ?? "")
                let label = "\(category.id).\(library.language.rawValue): \(entry.word)"
                #expect(!word.isEmpty && entry.word.count <= 24, "\(label): empty or longer than 24")
                #expect(entry.word == entry.word.trimmingCharacters(in: .whitespaces), "\(label): spaces around the word")
                #expect(!hint.isEmpty && (entry.hint ?? "").count <= 24, "\(label): no hint or hint longer than 24")
                #expect(!hint.contains(word) && !word.contains(hint), "\(label): the hint contains the word or is part of it")
                #expect(hint != Self.key(category.title), "\(label): the hint is the category name")
            }
        }
    }

    @Test(arguments: DeckLanguage.allCases)
    func noWordIsRepeatedInTheSameLanguage(language: DeckLanguage) {
        let library = Library(language: language)
        var seen: [String: String] = [:]
        for category in library.categories {
            for entry in category.words {
                let word = Self.key(entry.word)
                #expect(seen[word] == nil, "\(entry.word) in \(category.id) and \(seen[word] ?? "")")
                seen[word] = category.id
            }
        }
    }

    @Test(arguments: DeckLanguage.allCases)
    func everyQuestionPairHasTwoDifferentQuestions(language: DeckLanguage) {
        let library = Library(language: language)
        #expect(Set(library.questions.map(\.id)).count == library.questions.count, "repeated question id")
        #expect(Set(library.questions.map { Self.key($0.crew) }).count == library.questions.count, "repeated question")
        for pair in library.questions {
            #expect(pair.crew != pair.impostor, "\(pair.id)")
            #expect(pair.crew.hasSuffix("?") && pair.impostor.hasSuffix("?"), "\(pair.id): not a question")
        }
    }
}
