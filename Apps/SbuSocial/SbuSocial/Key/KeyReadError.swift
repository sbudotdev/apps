/// Why a scan gave no tag.
nonisolated enum KeyReadError: Error, Equatable {
    /// You closed the sheet.
    case cancelled
    /// The tag was read and not accepted.
    case refused
    /// No tag in time, or NFC was busy.
    case failed
}
