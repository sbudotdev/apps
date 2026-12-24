/// Whether the app may read the Photos library.
nonisolated enum LibraryAccess: Sendable {
    case notAsked
    case allowed
    case denied
}
