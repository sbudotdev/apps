import Foundation

/// A way a copy is printed, like foil. Stored in collection entries by `id`.
nonisolated struct Finish: Sendable, Identifiable {
    let id: String
    let label: LocalizedStringResource
}
