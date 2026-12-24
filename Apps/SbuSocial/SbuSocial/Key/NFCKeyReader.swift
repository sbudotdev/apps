import CoreNFC

/// The system NFC sheet. It polls the tags that answer with the same identifier at every reading
/// (ISO 14443 stickers, cards and fobs, and ISO 15693) and never reads or writes their memory.
final class NFCKeyReader: KeyReading {
    /// How long the sheet of one scan takes to leave before the next can open.
    private static let sheetExit = Duration.seconds(1)

    private var scan: NFCKeyScan?
    private var lastEnd: ContinuousClock.Instant?

    var isAvailable: Bool { NFCTagReaderSession.readingAvailable }

    func read(message: String, refusal: @escaping @Sendable (Data) -> String?) async throws(KeyReadError) -> Data {
        if let lastEnd { try? await Task.sleep(until: lastEnd + Self.sheetExit) }
        let result = await withCheckedContinuation { continuation in
            let scan = NFCKeyScan(message: message, refusal: refusal, continuation: continuation)
            self.scan = scan
            scan.start()
        }
        scan = nil
        lastEnd = .now
        return try result.get()
    }
}
