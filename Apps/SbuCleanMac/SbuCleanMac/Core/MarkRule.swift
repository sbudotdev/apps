import Foundation

/// One rule of Auto Mark: which photo of a group deserves to stay.
nonisolated enum MarkRule: String, CaseIterable, Codable, Identifiable, Sendable {
    case highestResolution
    case largestFile
    case rawOverJPEG
    case oldest
    case cleanName
    case favoriteOrEdited
    case sharpest

    var id: String {
        rawValue
    }

    /// The items the rule keeps: the best by its measure, and everything tied with it.
    func winners(among items: [PhotoItem]) -> [PhotoItem] {
        switch self {
        case .highestResolution:
            return best(items) { $0.pixelCount }
        case .largestFile:
            return best(items) { $0.byteSize }
        case .rawOverJPEG:
            return best(items) { $0.isRAW ? 1 : 0 }
        case .oldest:
            // A photo without a date is the newest: it never beats one that has it.
            return best(items) { -($0.captureDate ?? .distantFuture).timeIntervalSinceReferenceDate }
        case .cleanName:
            return best(items) { CopyName.looksLikeCopy($0.name) ? 0 : 1 }
        case .favoriteOrEdited:
            return best(items) { $0.isFavorite || $0.isEdited ? 1 : 0 }
        case .sharpest:
            // Only a clear difference counts, as in the best shot of Sbu Clean.
            let top = items.map(\.sharpness).max() ?? 0
            return items.filter { $0.sharpness * BestShot.sharpnessRatio >= top }
        }
    }

    private func best<Score: Comparable>(_ items: [PhotoItem], by score: (PhotoItem) -> Score) -> [PhotoItem] {
        guard let top = items.map(score).max() else { return [] }

        return items.filter { score($0) == top }
    }
}
