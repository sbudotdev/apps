import SwiftUI

extension RemovalSkip {
    /// Why the item stayed, in a few words.
    var title: LocalizedStringKey {
        switch self {
        case .missing: "Non trovato"
        case .changed: "Cambiato dopo la ricerca"
        case .keeperGone: "La foto da tenere non c'è più"
        case .noTrash: "Il volume non ha un Cestino"
        case .declined: "Non confermato in Foto"
        case .failed: "Non spostato"
        }
    }
}
