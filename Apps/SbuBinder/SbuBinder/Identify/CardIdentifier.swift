import CoreImage

/// Picture in, cards out: the whole identification, apart from the camera, so it runs on photos in tests.
///
/// 1. Finds the card and flattens it.
/// 2. Reads the identifying line on its strip and looks it up.
/// 3. When the line gives nothing, compares the illustration with the catalog's feature prints.
nonisolated struct CardIdentifier: Sendable {
    let pack: GamePack
    let catalog: CardCatalog
    /// `nil` turns the illustration fallback off.
    let prints: PrintIndex?
    // ponytail: CIContext is thread-safe, Apple documents it; one per identifier, reused for every frame.
    nonisolated(unsafe) private let context = CIContext()

    init(pack: GamePack, catalog: CardCatalog, prints: PrintIndex?) {
        self.pack = pack
        self.catalog = catalog
        self.prints = prints
    }

    @concurrent
    func identify(_ image: CIImage) async -> Identification {
        identifySynchronously(image)
    }

    func identifySynchronously(_ image: CIImage) -> Identification {
        let (cards, outline) = CardStraightener.straighten(image, aspectRatio: pack.cardAspectRatio)
        guard let first = cards.first else { return .noCard }
        var line: LineReading?
        for card in cards {
            guard let reading = LineReader.read(card: card, pack: pack, context: context)?.reading else { continue }
            line = line ?? reading
            let ids = lookUp(reading.key)
            if !ids.isEmpty {
                return Identification(foundCard: true, line: reading, candidates: ids.map { Candidate(cardID: $0, source: .line, confidence: 1) }, outline: outline)
            }
        }
        return Identification(foundCard: true, line: line, candidates: artCandidates(first), outline: outline)
    }

    /// The cards with this key, or with the closest key OCR could have meant.
    func lookUp(_ key: String) -> [String] {
        let exact = catalog.cardIDs(lineKey: key)
        if !exact.isEmpty { return exact }
        for alternative in pack.keyAlternatives(key) {
            let ids = catalog.cardIDs(lineKey: alternative)
            if !ids.isEmpty { return ids }
        }
        return []
    }

    private func artCandidates(_ card: CIImage) -> [Candidate] {
        guard let prints, let image = context.createCGImage(card, from: card.extent),
              let print = PrintIndex.featurePrint(of: image, region: PrintIndex.visionRegion(pack.artRegion)) else { return [] }
        // shortcut: distance 0 maps to 1 and 1.0 or more to 0; recalibrate on real photos.
        return prints.nearest(to: print).map { Candidate(cardID: $0.id, source: .art, confidence: Double(max(0, 1 - $0.distance))) }
    }
}
