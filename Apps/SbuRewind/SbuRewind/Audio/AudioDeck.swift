import AVFoundation
import Observation
import UIKit

/// The microphone and the speaker: records a clip of up to eight seconds and plays one forwards or backwards,
/// in a loop, slower. One audio session for both, out of the loudspeaker rather than the earpiece.
@Observable
final class AudioDeck {
    enum Permission { case undetermined, granted, denied }

    static let maxDuration: TimeInterval = 8
    static let slowRate: Float = 0.75

    private(set) var permission: Permission
    private(set) var isRecording = false
    private(set) var isPlaying = false
    /// Set when a call, Siri or an alarm cut a recording: the attempt is thrown away.
    var wasInterrupted = false
    /// Bumps when a recording starts and when it stops: the `tick` haptic.
    private(set) var recordingTicks = 0

    private var recorder: AVAudioRecorder?
    private var isSessionActive = false
    private var recorderDelegate: RecorderDelegate?
    private var onRecorded: ((Bool) -> Void)?
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let pitch = AVAudioUnitTimePitch()
    /// Bumps on every play and stop, so a finished buffer from an older play leaves the state alone.
    private var playback = 0
    /// UI tests have no voice to give: the microphone returns a synthetic clip instead.
    #if DEBUG
    private let isMicrophoneFake = ProcessInfo.processInfo.arguments.contains("-fakeMicrophone")
    #else
    private let isMicrophoneFake = false
    #endif

    init() {
        permission = isMicrophoneFake ? .granted : Self.currentPermission
        engine.attach(player)
        engine.attach(pitch)
        let center = NotificationCenter.default
        center.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] note in
            let began = (note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt) == AVAudioSession.InterruptionType.began.rawValue
            MainActor.assumeIsolated { if began { self?.interrupt() } }
        }
        center.addObserver(forName: AVAudioSession.routeChangeNotification, object: nil, queue: .main) { [weak self] note in
            let reason = (note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt) == AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue
            MainActor.assumeIsolated { if reason { self?.stop() } }
        }
        center.addObserver(forName: AVAudioSession.mediaServicesWereResetNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.isSessionActive = false }
        }
        center.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.interrupt() }
        }
    }

    private static var currentPermission: Permission {
        switch AVAudioApplication.shared.recordPermission {
        case .granted: .granted
        case .denied: .denied
        default: .undetermined
        }
    }

    /// Asks for the microphone the first time Record is tapped, never at launch.
    func requestPermission() async -> Bool {
        if permission == .undetermined {
            permission = await AVAudioApplication.requestRecordPermission() ? .granted : .denied
        }
        return permission == .granted
    }

    // MARK: Recording

    /// Records into `url` until `stopRecording()` or eight seconds. `done` gets true when the file is complete,
    /// false when the recording failed or was interrupted. With `-fakeMicrophone`, writes `imitating` backwards
    /// (a perfect imitation), or the phone reading a phrase when there is nothing to imitate.
    func record(to url: URL, imitating original: URL? = nil, done: @escaping (Bool) -> Void) {
        stop()
        wasInterrupted = false
        if isMicrophoneFake {
            fakeRecord(to: url, imitating: original, done: done)
            return
        }
        guard activateSession() else { return done(false) }
        let settings: [String: Any] = [AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: 44_100, AVNumberOfChannelsKey: 1]
        guard let recorder = try? AVAudioRecorder(url: url, settings: settings) else { return done(false) }
        let delegate = RecorderDelegate { [weak self] success in
            MainActor.assumeIsolated { self?.finishRecording(success) }
        }
        recorder.delegate = delegate
        self.recorder = recorder
        recorderDelegate = delegate
        onRecorded = done
        guard recorder.record(forDuration: Self.maxDuration) else { return finishRecording(false) }
        isRecording = true
        recordingTicks += 1
    }

    func stopRecording() {
        recorder?.stop()
    }

    private func finishRecording(_ success: Bool) {
        guard isRecording || onRecorded != nil else { return }
        if isRecording { recordingTicks += 1 }
        isRecording = false
        recorder = nil
        recorderDelegate = nil
        let done = onRecorded
        onRecorded = nil
        done?(success && !wasInterrupted)
    }

    private func interrupt() {
        isSessionActive = false
        if isRecording {
            wasInterrupted = true
            recorder?.stop()
            recorder?.deleteRecording()
        }
        stop()
    }

    private func fakeRecord(to url: URL, imitating original: URL?, done: @escaping (Bool) -> Void) {
        Task {
            let clip: AudioClip? = if let original, let source = try? AudioClip(contentsOf: original) {
                source.reversed
            } else {
                await PhoneVoice.read(Phrases.italian[2], language: .italian)?.clip
            }
            guard let clip, (try? clip.write(to: url)) != nil else { return done(false) }
            recordingTicks += 2
            done(true)
        }
    }

    // MARK: Playing

    /// Plays `clip`, backwards if asked, at 0.75x when `slow`, again and again when `loop`.
    /// `then` runs when it ends by itself, not when stopped.
    func play(_ clip: AudioClip, reversed: Bool = false, slow: Bool = false, loop: Bool = false, then: (@MainActor @Sendable () -> Void)? = nil) {
        stop()
        guard !clip.samples.isEmpty, activateSession(),
              let format = AVAudioFormat(standardFormatWithSampleRate: clip.sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(clip.samples.count))
        else { return }
        let samples = reversed ? clip.samples.reversed() : clip.samples
        buffer.frameLength = buffer.frameCapacity
        samples.withUnsafeBufferPointer { buffer.floatChannelData![0].update(from: $0.baseAddress!, count: samples.count) }

        engine.disconnectNodeOutput(player)
        engine.disconnectNodeOutput(pitch)
        engine.connect(player, to: pitch, format: format)
        engine.connect(pitch, to: engine.mainMixerNode, format: format)
        pitch.rate = slow ? Self.slowRate : 1
        guard (try? engine.start()) != nil else { return }

        playback += 1
        let current = playback
        player.scheduleBuffer(buffer, at: nil, options: loop ? .loops : [], completionCallbackType: .dataPlayedBack) { [weak self] _ in
            Task { @MainActor in
                guard let self, self.playback == current else { return }
                self.isPlaying = false
                then?()
            }
        }
        player.play()
        isPlaying = true
    }

    /// Stops what is playing.
    func stop() {
        playback += 1
        if player.engine != nil { player.stop() }
        isPlaying = false
    }

    /// Sets up and activates the session once; again after an interruption deactivated it.
    private func activateSession() -> Bool {
        guard !isSessionActive else { return true }
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetoothHFP, .allowBluetoothA2DP])
            try session.setActive(true)
            isSessionActive = true
            return true
        } catch {
            return false
        }
    }

    private final class RecorderDelegate: NSObject, AVAudioRecorderDelegate {
        let finished: @Sendable (Bool) -> Void
        init(finished: @escaping @Sendable (Bool) -> Void) { self.finished = finished }

        nonisolated func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
            DispatchQueue.main.async { self.finished(flag) }
        }

        nonisolated func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
            DispatchQueue.main.async { self.finished(false) }
        }
    }
}
