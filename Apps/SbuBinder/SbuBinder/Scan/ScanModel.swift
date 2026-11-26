import AVFoundation
import CoreImage
import Observation
import SbuKit

/// The scanner: camera, identification of each frame, and what happens with a card once it is known.
///
/// In confirm mode a card found on two frames in a row is proposed ("È questa?") and a tap saves it. In
/// burst mode a card found on three frames in a row is saved on its own, with a haptic and an undo.
@Observable
final class ScanModel {
    enum Mode: Hashable { case confirm, burst }

    private(set) var state: CameraState = .idle
    var mode: Mode = .confirm
    /// The finish saved copies get; stays as set between cards.
    var finish: String
    /// The card waiting for "È questa?" in confirm mode; frames are ignored meanwhile.
    private(set) var proposal: Proposal?
    /// The last copy saved, until the next one: what "Annulla" takes back.
    private(set) var lastSaved: CollectionEntry?
    private(set) var savedCount = 0
    /// The cards saved in this session, latest first, for the strip under the frame.
    private(set) var sessionSaves: [String] = []
    var isFoil: Bool {
        get { finish != library.pack.finishes.first?.id }
        set {
            let ids = library.pack.finishes.map(\.id)
            if let id = newValue ? ids.dropFirst().first : ids.first { finish = id }
        }
    }

    /// Whether the last frame had a card in it, for the hint under the frame.
    private(set) var seesCard = false
    private(set) var isTorchOn = false

    struct Proposal: Equatable {
        let candidates: [String]
        let language: String
    }

    let library: Library
    let collection: CardCollection
    let store: CollectionStore
    @ObservationIgnored let isDemo: Bool
    @ObservationIgnored private var voter = FrameVoter()
    @ObservationIgnored private var proposer = FrameVoter(framesNeeded: 2)
    @ObservationIgnored private var isVisible = false
    @ObservationIgnored private lazy var engine = CardCaptureEngine { [weak self] frame in
        Task { @MainActor in await self?.handle(frame) }
    }

    init(library: Library, collection: CardCollection, store: CollectionStore, isDemo: Bool = LaunchMode.isDemo) {
        self.library = library
        self.collection = collection
        self.store = store
        self.isDemo = isDemo
        finish = library.pack.finishes.first?.id ?? ""
    }

    var session: AVCaptureSession { engine.session }

    func appear() async {
        isVisible = true
        guard !isDemo else {
            state = .unavailable
            return
        }
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: break
        case .notDetermined:
            guard await AVCaptureDevice.requestAccess(for: .video) else {
                state = .denied
                return
            }
        default:
            state = .denied
            return
        }
        guard isVisible else { return }
        state = await engine.start() ? .running : .unavailable
        if !isVisible { engine.stop() }
    }

    func disappear() {
        isVisible = false
        isTorchOn = false
        engine.setTorch(false)
        engine.stop()
    }

    func toggleTorch() {
        isTorchOn.toggle()
        engine.setTorch(isTorchOn)
    }

    /// Saves the proposed card, or the one picked among several.
    func confirm(_ cardID: String) {
        guard let proposal else { return }
        save(cardID, language: proposal.language)
        self.proposal = nil
        proposer = FrameVoter(framesNeeded: 2)
    }

    /// "No": drops the proposal and keeps looking.
    func reject() {
        proposal = nil
        proposer = FrameVoter(framesNeeded: 2)
    }

    func undo() {
        guard let lastSaved else { return }
        store.remove(oneOf: lastSaved)
        self.lastSaved = nil
        savedCount = max(0, savedCount - 1)
        if !sessionSaves.isEmpty { sessionSaves.removeFirst() }
    }

    /// Screenshots and UI tests: no camera, so a tap stands for a card read on its line.
    func proposeDemoCard() {
        guard isDemo, proposal == nil else { return }
        proposal = Proposal(candidates: ["1"], language: library.defaultLanguage)
    }

    private func handle(_ frame: CIImage) async {
        defer { engine.ready() }
        guard isVisible, proposal == nil, let identifier = library.identifier else { return }
        let result = await identifier.identify(frame)
        seesCard = result.foundCard
        let language = result.line?.language ?? library.defaultLanguage
        switch mode {
        case .burst:
            let vote: FrameVoter.Frame = result.foundCard ? (result.sureCardID.map { .card($0) } ?? .unknown) : .noCard
            if let id = voter.add(vote) { save(id, language: language) }
        case .confirm:
            let top: FrameVoter.Frame = result.foundCard ? (result.candidates.first.map { .card($0.cardID) } ?? .unknown) : .noCard
            if proposer.add(top) != nil {
                proposal = Proposal(candidates: result.candidates.map(\.cardID), language: language)
            }
        }
    }

    private func save(_ cardID: String, language: String) {
        let copy = CopyKey(game: library.pack.id, cardID: cardID, language: language, finish: finish)
        lastSaved = store.add(copy, to: collection)
        savedCount += 1
        sessionSaves.insert(cardID, at: 0)
    }
}
