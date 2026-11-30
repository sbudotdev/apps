import AVFoundation

/// Mono audio in memory: the unit the game records, reverses and scores.
nonisolated struct AudioClip: Equatable, Sendable {
    var samples: [Float]
    var sampleRate: Double

    var duration: Double { Double(samples.count) / sampleRate }

    /// The clip played backwards.
    var reversed: AudioClip { AudioClip(samples: samples.reversed(), sampleRate: sampleRate) }

    /// Reads the first channel of an audio file as floats.
    init(contentsOf url: URL) throws {
        let file = try AVAudioFile(forReading: url, commonFormat: .pcmFormatFloat32, interleaved: false)
        let frames = AVAudioFrameCount(file.length)
        guard frames > 0, let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: frames) else {
            self.init(samples: [], sampleRate: file.processingFormat.sampleRate)
            return
        }
        try file.read(into: buffer)
        let channel = buffer.floatChannelData![0]
        self.init(samples: Array(UnsafeBufferPointer(start: channel, count: Int(buffer.frameLength))),
                  sampleRate: file.processingFormat.sampleRate)
    }

    init(samples: [Float], sampleRate: Double) {
        self.samples = samples
        self.sampleRate = sampleRate
    }

    /// Writes the clip: AAC when the extension is `m4a`, the format the share sheet sends; linear PCM otherwise.
    func write(to url: URL) throws {
        let format = url.pathExtension == "m4a" ? kAudioFormatMPEG4AAC : kAudioFormatLinearPCM
        let settings: [String: Any] = [AVFormatIDKey: format, AVSampleRateKey: sampleRate, AVNumberOfChannelsKey: 1]
        let file = try AVAudioFile(forWriting: url, settings: settings, commonFormat: .pcmFormatFloat32, interleaved: false)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(samples.count)) else { return }
        buffer.frameLength = AVAudioFrameCount(samples.count)
        samples.withUnsafeBufferPointer { buffer.floatChannelData![0].update(from: $0.baseAddress!, count: samples.count) }
        try file.write(from: buffer)
    }

    /// The clip at another sample rate, by linear interpolation: enough for 13 MFCCs up to 8 kHz.
    func resampled(to rate: Double) -> AudioClip {
        guard rate != sampleRate, samples.count > 1 else { return AudioClip(samples: samples, sampleRate: rate) }
        let step = sampleRate / rate
        let count = Int(Double(samples.count - 1) / step) + 1
        var out = [Float](repeating: 0, count: count)
        for index in 0..<count {
            let position = Double(index) * step
            let left = Int(position)
            let right = min(left + 1, samples.count - 1)
            let fraction = Float(position - Double(left))
            out[index] = samples[left] + (samples[right] - samples[left]) * fraction
        }
        return AudioClip(samples: out, sampleRate: rate)
    }

    /// The clip without the quiet head and tail: frames of 10 ms below a tenth of the loudest frame.
    func trimmingSilence() -> AudioClip {
        let frame = max(1, Int(sampleRate / 100))
        let rms = stride(from: 0, to: samples.count, by: frame).map { start in
            let slice = samples[start..<min(start + frame, samples.count)]
            return (slice.reduce(0) { $0 + $1 * $1 } / Float(slice.count)).squareRoot()
        }
        guard let peak = rms.max(), peak >= Self.silenceFloor else { return AudioClip(samples: [], sampleRate: sampleRate) }
        let threshold = peak * 0.1
        let first = rms.firstIndex { $0 >= threshold }!
        let last = rms.lastIndex { $0 >= threshold }!
        return AudioClip(samples: Array(samples[(first * frame)..<min((last + 1) * frame, samples.count)]), sampleRate: sampleRate)
    }

    /// Below this RMS a clip is silence: about -54 dBFS.
    static let silenceFloor: Float = 0.002
}
