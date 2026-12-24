import Foundation

extension SnapCommand {
    /// The name under its group's heading: "Sinistra" under "Metà".
    nonisolated var title: LocalizedStringResource {
        switch self {
        case .leftHalf, .leftThird, .leftTwoThirds: "Sinistra"
        case .rightHalf, .rightThird, .rightTwoThirds: "Destra"
        case .topHalf: "Sopra"
        case .bottomHalf: "Sotto"
        case .centerThird, .centerTwoThirds: "Centro"
        case .topLeft, .topLeftSixth: "In alto a sinistra"
        case .topRight, .topRightSixth: "In alto a destra"
        case .bottomLeft, .bottomLeftSixth: "In basso a sinistra"
        case .bottomRight, .bottomRightSixth: "In basso a destra"
        case .topCenterSixth: "In alto al centro"
        case .bottomCenterSixth: "In basso al centro"
        case .maximize: "Ingrandisci"
        case .center: "Centra"
        case .restore: "Ripristina"
        case .nextDisplay: "Schermo successivo"
        case .previousDisplay: "Schermo precedente"
        }
    }

    nonisolated var group: CommandGroup {
        CommandGroup.allCases.first { $0.commands.contains(self) } ?? .screen
    }

    /// The name that stands alone, for VoiceOver and for sentences: "Metà, Sinistra", "Ingrandisci".
    nonisolated var fullTitle: String {
        group == .screen ? String(localized: title) : String(localized: "\(String(localized: group.title)), \(String(localized: title))")
    }
}
