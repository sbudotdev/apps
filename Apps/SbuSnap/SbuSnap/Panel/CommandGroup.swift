import Foundation

/// The commands as the panel and Settings list them.
nonisolated enum CommandGroup: CaseIterable, Identifiable, Sendable {
    case halves, quarters, thirds, twoThirds, sixths, screen

    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .halves: "Metà"
        case .quarters: "Quarti"
        case .thirds: "Terzi"
        case .twoThirds: "Due terzi"
        case .sixths: "Sesti"
        case .screen: "Schermo"
        }
    }

    var commands: [SnapCommand] {
        switch self {
        case .halves: [.leftHalf, .rightHalf, .topHalf, .bottomHalf]
        case .quarters: [.topLeft, .topRight, .bottomLeft, .bottomRight]
        case .thirds: [.leftThird, .centerThird, .rightThird]
        case .twoThirds: [.leftTwoThirds, .centerTwoThirds, .rightTwoThirds]
        case .sixths: [.topLeftSixth, .topCenterSixth, .topRightSixth, .bottomLeftSixth, .bottomCenterSixth, .bottomRightSixth]
        case .screen: [.maximize, .center, .restore, .nextDisplay, .previousDisplay]
        }
    }
}
