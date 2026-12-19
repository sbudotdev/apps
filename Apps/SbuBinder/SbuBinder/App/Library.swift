import Foundation
import Observation

/// The pack the app works with, its catalog and the identifier built on them, shared by every screen.
@Observable
final class Library {
    let pack: GamePack
    /// `nil` only when the catalog file is missing from the bundle (a build without the catalog step).
    let catalog: CardCatalog?
    private(set) var sets: [CardSet] = []
    private(set) var setOfCard: [String: String] = [:]
    /// The cards that make up their set; the rest are promos and event cards filed under it.
    private(set) var mainCards: Set<String> = []
    /// Ready once the illustration index is loaded; until then the identifier reads lines only.
    private(set) var identifier: CardIdentifier?

    init(pack: GamePack = .lorcana, catalog: CardCatalog? = nil) {
        self.pack = pack
        self.catalog = catalog ?? CardCatalog.bundled(pack)
        if let catalog = self.catalog {
            identifier = CardIdentifier(pack: pack, catalog: catalog, prints: nil)
        }
    }

    /// Sets and the illustration index, off the main actor; called once at launch.
    func load() async {
        guard let catalog, sets.isEmpty else { return }
        sets = catalog.sets()
        setOfCard = catalog.setCodes()
        mainCards = catalog.mainCardIDs()
        let prints = await PrintIndexLoader.load(catalog: catalog, pack: pack)
        identifier = CardIdentifier(pack: pack, catalog: catalog, prints: prints)
    }

    func card(_ id: String) -> CatalogCard? {
        catalog?.card(id: id)
    }

    /// The finishes a card was printed in, by id; all the pack's when the catalog does not say.
    func finishIDs(of cardID: String) -> [String] {
        catalog?.saleCard(id: cardID)?.finishes ?? pack.finishes.map(\.id)
    }

    /// A copy of the card in `finish`, or in the one finish it exists in: an Enchanted is always foil.
    func copy(_ cardID: String, language: String, finish: String) -> CopyKey {
        let printed = finishIDs(of: cardID)
        return CopyKey(game: pack.id, cardID: cardID, language: language,
                       finish: printed.contains(finish) ? finish : printed.first ?? finish)
    }

    /// The collection's cards of this pack, each with every copy counted, whatever finish or language.
    func ownedCards(in collection: CardCollection) -> [OwnedCard] {
        let entries = (collection.entries ?? []).filter { $0.game == pack.id }
        let normal = pack.finishes.first?.id
        return Dictionary(grouping: entries, by: \.cardID).map { id, copies in
            OwnedCard(
                cardID: id,
                setCode: setOfCard[id] ?? "",
                number: card(id)?.number ?? 0,
                copies: copies.reduce(0) { $0 + $1.quantity },
                hasFoil: copies.contains { $0.finish != normal }
            )
        }
    }

    func setName(_ code: String) -> String {
        sets.first { $0.code == code }?.name ?? code
    }

    /// The language a copy added by hand starts in: the app's, when copies come in it.
    var defaultLanguage: String {
        let app = Bundle.main.preferredLocalizations.first ?? "en"
        return pack.languages.contains(app) ? app : "en"
    }
}
