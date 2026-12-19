/// Which copy a scan or a manual add means: the card, its finish, the language it is printed in and its condition.
nonisolated struct CopyKey: Sendable, Hashable {
    let game: String
    let cardID: String
    let language: String
    let finish: String
    var condition = CardCondition.nearMint
}
