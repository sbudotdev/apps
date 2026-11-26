import CoreGraphics
import Foundation

/// Everything Sbu Binder knows about one card game: where its catalog is, where the identifying
/// line sits on a card, how to read it and which finishes a copy can have.
///
/// Collections and the scan pipeline only go through this type: nothing outside a pack's own folder
/// knows which game it is.
nonisolated struct GamePack: Sendable, Identifiable {
    /// Stored in every collection entry; never changes once shipped.
    let id: String
    /// The game's name as players write it, untranslated.
    let name: String
    /// The catalog file in the app bundle, without extension (`.sqlite`).
    let catalogResource: String
    /// Width over height of the card, portrait.
    let cardAspectRatio: CGFloat
    /// Where the identifying line can be, on the card standing upright, tried in order.
    let lineRegions: [LineRegion]
    /// The illustration, on the card standing upright, in top-left normalized coordinates.
    /// The catalog's feature prints are made from the same window.
    let artRegion: CGRect
    /// Reads one line of recognized text; `nil` when it is not an identifying line.
    let readLine: @Sendable (String) -> LineReading?
    /// Other keys OCR could have meant for a key the catalog lacks, most likely first.
    let keyAlternatives: @Sendable (String) -> [String]
    /// The languages copies are printed in, lowercased ISO 639-1, for adding a card by hand.
    let languages: [String]
    /// The ways a copy can be printed; the first is the default.
    let finishes: [Finish]
}
