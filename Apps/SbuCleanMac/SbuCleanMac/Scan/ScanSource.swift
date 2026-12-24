import Foundation

/// A source ready to be read: a folder the app can open, or the Photos library.
nonisolated enum ScanSource: Sendable {
    case folder(URL, id: UUID)
    case library(id: UUID)
}
