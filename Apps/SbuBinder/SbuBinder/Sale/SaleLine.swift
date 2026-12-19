import Foundation

/// Copies of one kind going out for sale, at one price.
nonisolated struct SaleLine: Sendable, Hashable {
    let card: SaleCard
    let language: String
    let finish: String
    let condition: CardCondition
    let quantity: Int
    /// Euro for one copy.
    let price: Decimal
}
