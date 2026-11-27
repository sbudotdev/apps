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
    /// Kept between sessions: who scans in bursts does it every time.
    var mode: Mode = UserDefaults.standard.bool(forKey: "scanInBursts") ? .burst : .confirm {
        didSet { UserDefaults.standard.set(mode == .burst, forKey: "scanInBursts") }
    }
    /// The finish saved copies get; stays as set between cards.
    var finish: String
    /// The card waiting for "È questa?" in confirm mode; frames are ignored meanwhile.
    private(set) var proposal: Proposal?
    /// What this session saved, latest first: the counter, the list and what "Annulla" takes back.
    private(set) var log = SessionLog()
    /// The last card saved, flying from the frame to the counter; a new value for every save.
    private(set) var flight: Flight?
    var isFoil: Bool {
        get { isFoil(finish) }
        set { finish = finish(foil: newValue) }
    }

    /// The proposed card's finish, as its own Foil toggle shows it.
    var isProposalFoil: Bool {
        get { proposal.map { isFoil($0.finish) } ?? false }
        set { proposal?.finish = finish(foil: newValue) }
    }

    /// The proposed card's language, as its own menu shows it.
    var proposalLanguage: String {
        get { proposal?.language ?? library.defaultLanguage }
        set { proposal?.language = newValue }
    }

    var savedCount: Int { log.count }
    var lastSaved: CopyKey? { log.latest }

    /// Whether the last frame had a card in it, for the hint under the frame.
    private(set) var seesCard = false
    /// Where the card is in the last frame, to draw around it.
    private(set) var outline: CardOutline?
    private(set) var isTorchOn = false

    struct Proposal: Equatable {
        let candidates: [String]
        /// Read on the card's line; when only the illustration matched, the session's last language.
        var language: String
        /// Starts as the Foil toggle says; the panel can change it for this card only.
        var finish: String
    }

    struct Flight: Equatable {
        let number: Int
        let cardID: String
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
        outline = nil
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
        save(CopyKey(game: library.pack.id, cardID: cardID, language: proposal.language, finish: proposal.finish))
        self.proposal = nil
        proposer = FrameVoter(framesNeeded: 2)
    }

    /// "No": drops the proposal and keeps looking.
    func reject() {
        proposal = nil
        proposer = FrameVoter(framesNeeded: 2)
    }

    /// Takes back the last copy saved; again for the one before.
    func undo() {
        if let lastSaved { removeOne(lastSaved) }
    }

    /// One copy of this kind fewer, in the collection and in the session.
    func removeOne(_ copy: CopyKey) {
        if let entry = store.entry(copy, in: collection) { store.remove(oneOf: entry) }
        log.removeOne(copy)
    }

    /// The last copy saved was foil after all, or was not: it moves to the other finish.
    func switchLastFinish() {
        guard let lastSaved else { return }
        let switched = CopyKey(game: lastSaved.game, cardID: lastSaved.cardID, language: lastSaved.language,
                               finish: finish(foil: !isFoil(lastSaved.finish)))
        if let entry = store.entry(lastSaved, in: collection) { store.remove(oneOf: entry) }
        store.add(switched, to: collection)
        log.replaceLatest(with: switched)
    }

    func isFoil(_ finish: String) -> Bool {
        finish != library.pack.finishes.first?.id
    }

    /// The pack's plain finish, or the first special one.
    private func finish(foil: Bool) -> String {
        let ids = library.pack.finishes.map(\.id)
        return (foil ? ids.dropFirst().first : ids.first) ?? finish
    }

    /// Screenshots and UI tests: no camera, so a tap stands for a card read on its line.
    func proposeDemoCard() {
        guard isDemo, proposal == nil else { return }
        proposal = Proposal(candidates: ["1"], language: library.defaultLanguage, finish: finish)
    }

    private func handle(_ frame: CIImage) async {
        defer { engine.ready() }
        guard isVisible, proposal == nil, let identifier = library.identifier else { return }
        let result = await identifier.identify(frame)
        seesCard = result.foundCard
        outline = result.outline
        // A batch is usually one language: without a line, the last card's beats the app's.
        let language = result.line?.language ?? log.latest?.language ?? library.defaultLanguage
        switch mode {
        case .burst:
            let vote: FrameVoter.Frame = result.foundCard ? (result.sureCardID.map { .card($0) } ?? .unknown) : .noCard
            if let id = voter.add(vote) { save(CopyKey(game: library.pack.id, cardID: id, language: language, finish: finish)) }
        case .confirm:
            let top: FrameVoter.Frame = result.foundCard ? (result.candidates.first.map { .card($0.cardID) } ?? .unknown) : .noCard
            if proposer.add(top) != nil {
                proposal = Proposal(candidates: result.candidates.map(\.cardID), language: language, finish: finish)
            }
        }
    }

    private func save(_ copy: CopyKey) {
        store.add(copy, to: collection)
        log.add(copy)
        flight = Flight(number: (flight?.number ?? 0) + 1, cardID: copy.cardID)
    }
}
