import Foundation

/// What tells a file is still the one the scan read: its size and modification date.
nonisolated struct FileStamp: Equatable, Sendable {
    var byteSize: Int64
    var modified: Date?
}
