import Foundation
import Testing
@testable import SbuBinder

struct RarityPricesTests {
    private func held(_ id: String, finish: String, quantity: Int = 1, price: Decimal? = nil) -> Holding {
        Holding(copy: CopyKey(game: "lorcana", cardID: id, language: "it", finish: finish), quantity: quantity, price: price)
    }

    private func foils(_ holdings: [Holding]) -> Int {
        let rarities = ["1": "Common", "2": "Enchanted"]
        return RarityPrices.foilCopies(in: holdings, plainFinish: "normal") { rarities[$0] }
    }

    @Test func aPlainCopyDoesNotCount() {
        #expect(foils([held("1", finish: "normal", quantity: 3)]) == 0)
    }

    @Test func aFoilWithItsOwnPriceDoesNotCount() {
        #expect(foils([held("1", finish: "foil", price: 2)]) == 0)
    }

    @Test func anEnchantedFoilDoesNotCount() {
        #expect(foils([held("2", finish: "foil")]) == 0)
    }

    @Test func aFoilCommonWithoutAPriceCounts() {
        #expect(foils([held("1", finish: "foil", quantity: 2), held("1", finish: "normal")]) == 2)
    }
}
