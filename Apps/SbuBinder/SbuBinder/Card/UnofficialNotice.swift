import SwiftUI

/// The notice that the app is not official. One text for every place it appears: the first launch,
/// settings, each card's page and the App Store listing.
enum UnofficialNotice {
    static let text: LocalizedStringResource = "Sbu Binder è un'app non ufficiale, gratuita e fatta da un fan: non è pubblicata, approvata né sostenuta da Disney o Ravensburger. Disney Lorcana © Disney. I nomi e le immagini delle carte appartengono a Disney e Ravensburger."
    static let source: LocalizedStringResource = "Dati delle carte da LorcanaJSON, immagini dal sito ufficiale delle carte Disney Lorcana di Ravensburger."
}
