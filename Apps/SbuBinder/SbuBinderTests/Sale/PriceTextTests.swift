import Foundation
import Testing
@testable import SbuBinder

struct PriceTextTests {
    @Test(arguments: [("0,10", "0.1"), ("0.10", "0.1"), (" 12 ", "12"), ("8,5", "8.5")])
    func readsEitherDecimalMark(text: String, price: String) {
        #expect(PriceText.price(text) == Decimal(string: price))
    }

    @Test(arguments: ["", "abc", "0", "0,00", "-1", "1.2.3", "1,234", "1.000,50", "1٢", "0,1٢"])
    func refusesWhatIsNotAPrice(text: String) {
        #expect(PriceText.price(text) == nil)
    }

    @Test func rarityPricesAreRemembered() throws {
        let defaults = try #require(UserDefaults(suiteName: "RarityPrices-\(UUID().uuidString)"))
        RarityPrices.save(["Common": "0,10"], to: defaults)
        #expect(RarityPrices.load(from: defaults) == ["Common": "0,10"])
    }
}
