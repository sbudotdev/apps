/// Which copy a scan or a manual add means: the card, its finish and the language it is printed in.
nonisolated struct CopyKey: Sendable, Hashable {
    let game: String
    let cardID: String
    let language: String
    let finish: String
}
