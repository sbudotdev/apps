import CoreNFC

/// One showing of the NFC sheet: it ends at the first tag, accepted or refused, or when you close it.
/// The identifier leaves through the continuation only; nothing here stores or prints it.
final class NFCKeyScan: NSObject, NFCTagReaderSessionDelegate {
    private let message: String
    private let refusal: @Sendable (Data) -> String?
    private var continuation: CheckedContinuation<Result<Data, KeyReadError>, Never>?

    init(message: String, refusal: @escaping @Sendable (Data) -> String?, continuation: CheckedContinuation<Result<Data, KeyReadError>, Never>) {
        self.message = message
        self.refusal = refusal
        self.continuation = continuation
    }

    func start() {
        // The delegate is called on the main queue, where this type lives.
        guard let session = NFCTagReaderSession(pollingOption: [.iso14443, .iso15693], delegate: self, queue: .main) else {
            return finish(.failure(.failed))
        }
        session.alertMessage = message
        session.begin()
    }

    func tagReaderSessionDidBecomeActive(_ session: NFCTagReaderSession) {}

    func tagReaderSession(_ session: NFCTagReaderSession, didDetect tags: [NFCTag]) {
        guard tags.count == 1, let identifier = Self.identifier(of: tags[0]) else {
            session.invalidate(errorMessage: String(localized: "Avvicina un tag alla volta."))
            return finish(.failure(.failed))
        }
        if let sentence = refusal(identifier) {
            session.invalidate(errorMessage: sentence)
            finish(.failure(.refused))
        } else {
            session.invalidate()
            finish(.success(identifier))
        }
    }

    func tagReaderSession(_ session: NFCTagReaderSession, didInvalidateWithError error: any Error) {
        let isCancelled = (error as? NFCReaderError)?.code == .readerSessionInvalidationErrorUserCanceled
        finish(.failure(isCancelled ? .cancelled : .failed))
    }

    /// The first answer wins: the session also reports its own end after a tag was read.
    private func finish(_ result: Result<Data, KeyReadError>) {
        continuation?.resume(returning: result)
        continuation = nil
    }

    private static func identifier(of tag: NFCTag) -> Data? {
        switch tag {
        case .miFare(let tag): tag.identifier
        case .iso7816(let tag): tag.identifier
        case .iso15693(let tag): tag.identifier
        case .feliCa(let tag): tag.currentIDm
        @unknown default: nil
        }
    }
}
