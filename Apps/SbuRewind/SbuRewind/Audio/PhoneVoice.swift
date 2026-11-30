@preconcurrency import AVFoundation

/// The phone reads a phrase with the system voice of the language, into memory: the original of the solo
/// and daily games. Compact voices are already on the device: no network, no extra permission.
enum PhoneVoice {
    struct Reading {
        let clip: AudioClip
        /// False when the language's default voice is missing and another installed one read the phrase:
        /// the daily score is then not comparable with other phones.
        let isDefaultVoice: Bool
    }

    static func read(_ phrase: String, language: PhraseLanguage) async -> Reading? {
        let preferred = AVSpeechSynthesisVoice(language: language.voiceLanguage)
        let prefix = language.rawValue
        guard let voice = preferred ?? AVSpeechSynthesisVoice.speechVoices().first(where: { $0.language.hasPrefix(prefix) }) else {
            return nil
        }
        let utterance = AVSpeechUtterance(string: phrase)
        utterance.voice = voice
        let samples = await Collector().collect(utterance)
        guard let samples, !samples.0.isEmpty else { return nil }
        return Reading(clip: AudioClip(samples: samples.0, sampleRate: samples.1), isDefaultVoice: preferred != nil)
    }

    /// Gathers the synthesizer's buffers until the empty one that ends the utterance.
    private final class Collector: @unchecked Sendable {
        private let synthesizer = AVSpeechSynthesizer()
        private var samples: [Float] = []
        private var sampleRate = 22_050.0

        func collect(_ utterance: AVSpeechUtterance) async -> ([Float], Double)? {
            await withCheckedContinuation { continuation in
                synthesizer.write(utterance) { [self] buffer in
                    guard let pcm = buffer as? AVAudioPCMBuffer else { return }
                    guard pcm.frameLength > 0 else {
                        continuation.resume(returning: (samples, sampleRate))
                        return
                    }
                    sampleRate = pcm.format.sampleRate
                    let count = Int(pcm.frameLength)
                    if let floats = pcm.floatChannelData {
                        samples += UnsafeBufferPointer(start: floats[0], count: count)
                    } else if let ints = pcm.int16ChannelData {
                        samples += UnsafeBufferPointer(start: ints[0], count: count).map { Float($0) / Float(Int16.max) }
                    }
                }
            }
        }
    }
}
