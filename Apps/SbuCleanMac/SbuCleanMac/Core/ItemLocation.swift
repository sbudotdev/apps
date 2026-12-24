import Foundation

/// Where a photo lives: a file in a folder the user chose, or an item of the Photos library.
nonisolated enum ItemLocation: Hashable, Sendable {
    case file(URL)
    /// The PhotoKit local identifier.
    case library(String)
}
