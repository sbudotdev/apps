import Foundation
import Observation

/// Plays the water-eject tone for `WaterEject.duration`, or until stopped.
@Observable
final class WaterEjectModel {
    enum State: Equatable {
        case idle
        case playing(until: Date)
        /// The tone ran to its end; back to `idle` on the next start.
        case finished
    }

    private(set) var state = State.idle

    @ObservationIgnored private let duration: Duration
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private let play: () throws -> Void
    @ObservationIgnored private let silence: () -> Void
    @ObservationIgnored private var ending: Task<Void, Never>?

    init(duration: Duration = WaterEject.duration, now: @escaping () -> Date = { .now }, play: @escaping () throws -> Void, silence: @escaping () -> Void) {
        self.duration = duration
        self.now = now
        self.play = play
        self.silence = silence
    }

    /// The tone on the speaker; the sound for sleeping stops first.
    static func live(player: PlayerModel) -> WaterEjectModel {
        let audio = WaterEjectAudio()
        return WaterEjectModel {
            player.perform(.pause)
            try audio.play()
        } silence: {
            audio.silence()
        }
    }

    var isPlaying: Bool {
        if case .playing = state { true } else { false }
    }

    func start() {
        stop()
        do {
            try play()
        } catch {
            // Another app holds the audio, or a call is in progress.
            return
        }
        state = .playing(until: now().addingTimeInterval(duration / .seconds(1)))
        ending = Task { [duration] in
            try? await Task.sleep(for: duration)
            guard !Task.isCancelled else { return }
            self.end(as: .finished)
        }
    }

    func stop() {
        guard isPlaying else { return }
        end(as: .idle)
    }

    private func end(as next: State) {
        ending?.cancel()
        ending = nil
        silence()
        state = next
    }
}
