import SwiftUI

extension RulePreset {
    var title: LocalizedStringKey {
        switch self {
        case .best: "Tieni la migliore"
        case .originals: "Tieni gli originali"
        }
    }
}
