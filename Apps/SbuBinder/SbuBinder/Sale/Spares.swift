/// The copies beyond the ones you keep of each card, whatever finish, language or condition they are in.
nonisolated enum Spares {
    /// - Parameters:
    ///   - keeping: How many copies of each card stay.
    ///   - plainFinish: The pack's ordinary finish; any other is kept first.
    ///   - language: Copies in this language are kept before the others.
    static func of(_ holdings: [Holding], keeping: Int, plainFinish: String, language: String) -> [Holding] {
        Dictionary(grouping: holdings, by: \.copy.cardID).sorted { $0.key < $1.key }.flatMap { _, held -> [Holding] in
            var toKeep = keeping
            // Kept first: special finishes, then the best condition, then the app's language.
            return held.sorted { rank($0.copy, plainFinish, language) < rank($1.copy, plainFinish, language) }.compactMap { holding -> Holding? in
                let kept = min(toKeep, holding.quantity)
                toKeep -= kept
                guard holding.quantity > kept else { return nil }
                var spare = holding
                spare.quantity -= kept
                return spare
            }
        }
    }

    private static func rank(_ copy: CopyKey, _ plainFinish: String, _ language: String) -> (Int, CardCondition, Int, String) {
        (copy.finish == plainFinish ? 1 : 0, copy.condition, copy.language == language ? 0 : 1, copy.language)
    }
}
