/// The screens past the sources, in the order of the work.
enum Route: Hashable {
    case results
    /// Two photos of the group with this identifier, face to face.
    case compare(String)
    case review
}
