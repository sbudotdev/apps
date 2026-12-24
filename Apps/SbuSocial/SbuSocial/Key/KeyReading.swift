import Foundation

/// Reads one NFC tag's identifier. CoreNFC on an iPhone; a fake in tests and in the simulator.
protocol KeyReading {
    /// `false` on a device without NFC: the Chiave is not offered there.
    var isAvailable: Bool { get }

    /// Shows the scanning sheet with `message` and returns the identifier of the tag you bring near.
    /// - Parameter refusal: The sentence that ends the scan for a tag that is not accepted, shown in
    ///   the sheet; `nil` accepts it.
    func read(message: String, refusal: @escaping @Sendable (Data) -> String?) async throws(KeyReadError) -> Data
}
