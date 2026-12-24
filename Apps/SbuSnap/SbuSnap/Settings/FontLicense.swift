import Foundation

/// The two typefaces of the design system and their licence, the SIL Open Font License 1.1.
nonisolated enum FontLicense: String, CaseIterable, Identifiable, Sendable {
    case bricolage = "BricolageGrotesque-OFL"
    case plexMono = "IBMPlexMono-OFL"

    var id: Self { self }

    var name: String {
        switch self {
        case .bricolage: "Bricolage Grotesque"
        case .plexMono: "IBM Plex Mono"
        }
    }

    /// The whole licence as SbuKit ships it; the copyright line alone if the file is not found.
    var text: String {
        // SbuKit keeps its bundle to itself: its resources are in the bundle SwiftPM names after package and target.
        let kit = Bundle.main.url(forResource: "SbuKit_SbuKit", withExtension: "bundle").flatMap(Bundle.init(url:))
        if let file = kit?.url(forResource: rawValue, withExtension: "txt"), let text = try? String(contentsOf: file, encoding: .utf8) {
            return text
        }
        return switch self {
        case .bricolage: "Copyright 2022 The Bricolage Grotesque Project Authors. SIL Open Font License, Version 1.1."
        case .plexMono: "Copyright © 2017 IBM Corp. with Reserved Font Name \"Plex\". SIL Open Font License, Version 1.1."
        }
    }
}
