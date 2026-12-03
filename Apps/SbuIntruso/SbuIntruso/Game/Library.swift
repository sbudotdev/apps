import Foundation

/// The bundled words and questions of one language, read from `Decks/<id>.<language>.json`.
nonisolated struct Library: Sendable {
    let language: DeckLanguage
    let categories: [Category]
    let questions: [QuestionPair]

    init(language: DeckLanguage, bundle: Bundle = .main) {
        self.language = language
        categories = Category.bundledIDs.compactMap { Self.load(Category.self, "\($0).\(language.rawValue)", from: bundle) }
        questions = Self.load([QuestionPair].self, "questions.\(language.rawValue)", from: bundle) ?? []
    }

    private static func load<T: Decodable>(_ type: T.Type, _ name: String, from bundle: Bundle) -> T? {
        guard let url = bundle.url(forResource: name, withExtension: "json"), let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}
