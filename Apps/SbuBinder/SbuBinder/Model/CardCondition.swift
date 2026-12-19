/// How worn a copy is, on Cardmarket's scale, best first. Stored in collection entries by raw value.
nonisolated enum CardCondition: String, Sendable, CaseIterable, Comparable {
    case mint = "MT"
    case nearMint = "NM"
    case excellent = "EX"
    case good = "GD"
    case lightPlayed = "LP"
    case played = "PL"
    case poor = "PO"

    /// The name every shop uses, never translated.
    var name: String {
        switch self {
        case .mint: "Mint"
        case .nearMint: "Near Mint"
        case .excellent: "Excellent"
        case .good: "Good"
        case .lightPlayed: "Light Played"
        case .played: "Played"
        case .poor: "Poor"
        }
    }

    /// Better is smaller, so sorting puts the best copy first.
    static func < (left: CardCondition, right: CardCondition) -> Bool {
        (allCases.firstIndex(of: left) ?? 0) < (allCases.firstIndex(of: right) ?? 0)
    }
}
