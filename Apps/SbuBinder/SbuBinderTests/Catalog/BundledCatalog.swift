import Foundation
import Testing

/// The card catalog is git-ignored, so a fresh checkout, like CI's, tests the app without it.
nonisolated enum BundledCatalog {
    static let isBuilt = Bundle.main.url(forResource: "lorcana", withExtension: "sqlite") != nil
    static let missing: Comment = "Build the catalog with Tools/cards/build_lorcana.py"
}
