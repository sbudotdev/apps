import Foundation

/// A reader that answers with the tags it was given, in order, then keeps giving the last one.
/// Unit tests use it; so do UI tests and the simulator, which has no NFC, through `-SBU_FAKE_KEY 01,01,02`.
final class FakeKeyReader: KeyReading {
    private var tags: [Data]
    private(set) var messages: [String] = []
    /// Set to make the next scan end like a closed sheet.
    var isCancelling = false
    let isAvailable = true

    init(tags: [Data]) {
        self.tags = tags
    }

    #if DEBUG
    /// The tags named in the launch arguments, one byte each in hex.
    static var launched: FakeKeyReader? {
        guard let list = UserDefaults.standard.string(forKey: "SBU_FAKE_KEY") else { return nil }
        return FakeKeyReader(tags: list.split(separator: ",").compactMap { UInt8($0, radix: 16) }.map { Data([$0]) })
    }
    #endif

    func read(message: String, refusal: @escaping @Sendable (Data) -> String?) async throws(KeyReadError) -> Data {
        messages.append(message)
        if isCancelling {
            isCancelling = false
            throw .cancelled
        }
        guard let tag = tags.count > 1 ? tags.removeFirst() : tags.first else { throw .failed }
        if let sentence = refusal(tag) {
            messages.append(sentence)
            throw .refused
        }
        return tag
    }
}
