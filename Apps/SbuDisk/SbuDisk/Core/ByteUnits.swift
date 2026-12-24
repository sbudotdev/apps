import Foundation

/// How sizes are written: in powers of 1000 as the Finder does, or in powers of 1024.
nonisolated enum ByteUnits: String, Sendable, CaseIterable {
    case decimal
    case binary

    var style: ByteCountFormatStyle.Style {
        self == .decimal ? .file : .memory
    }

    /// "12,4 GB".
    func string(_ bytes: Int64, locale: Locale = .current) -> String {
        bytes.formatted(.byteCount(style: style, spellsOutZero: false).locale(locale))
    }

    /// A share of a folder, 0 to 1: one decimal under 10%, none above, and a plain 0% for a trace.
    static func percent(_ share: Double, locale: Locale = .current) -> String {
        let digits = share >= 0.0005 && share < 0.0995 ? 1 : 0
        return share.formatted(.percent.precision(.fractionLength(digits)).locale(locale))
    }

    /// Whole gigabytes for the figure, rounded down: never more free space than there is.
    func gigabytes(_ bytes: Int64) -> Int {
        Int(max(bytes, 0) / (self == .decimal ? 1_000_000_000 : 1_073_741_824))
    }
}
