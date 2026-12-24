import SwiftUI

extension MarkRule {
    /// What the rule keeps, as the list of rules says it.
    var title: LocalizedStringKey {
        switch self {
        case .highestResolution: "La risoluzione più alta"
        case .largestFile: "Il file più grande"
        case .rawOverJPEG: "RAW prima di JPEG"
        case .oldest: "La più vecchia"
        case .cleanName: "Il nome senza (1) o copia"
        case .favoriteOrEdited: "Preferita o modificata in Foto"
        case .sharpest: "La più nitida"
        }
    }
}
