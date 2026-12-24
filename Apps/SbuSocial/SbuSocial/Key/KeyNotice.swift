import Foundation

/// What a scan that did not work says, in the NFC sheet and under the button that started it.
nonisolated enum KeyNotice: Equatable {
    case notYourKey
    case unstableTag
    case failed

    var sentence: LocalizedStringResource {
        switch self {
        case .notYourKey: "Non è la tua chiave."
        case .unstableTag: "Questo tag cambia a ogni lettura: usane un altro."
        case .failed: "Lettura non riuscita. Riprova."
        }
    }
}
