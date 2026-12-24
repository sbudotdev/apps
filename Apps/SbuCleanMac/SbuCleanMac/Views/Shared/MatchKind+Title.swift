import SwiftUI

extension MatchKind {
    var title: LocalizedStringKey {
        switch self {
        case .identical: "Identiche"
        case .similar: "Simili"
        }
    }
}
