import Foundation

/// A price as typed, with a comma or a point.
nonisolated enum PriceText {
    /// Euro, above zero and with at most two decimals; `nil` for anything else, so a typo never becomes a price.
    static func price(_ text: String) -> Decimal? {
        let typed = text.trimmingCharacters(in: .whitespaces).replacing(",", with: ".")
        guard typed.wholeMatch(of: /[0-9]{1,6}(\.[0-9]{1,2})?/) != nil,
              let price = Decimal(string: typed, locale: Locale(identifier: "en_US_POSIX")), price > 0 else { return nil }
        return price
    }
}
