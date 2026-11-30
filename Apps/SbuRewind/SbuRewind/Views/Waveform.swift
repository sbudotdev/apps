import SbuKit
import SwiftUI

/// The clip as bars of loudness, in `inkMuted`: proof the microphone heard something.
struct Waveform: View {
    let clip: AudioClip?

    private static let bars = 48

    private var levels: [CGFloat] {
        guard let clip, !clip.samples.isEmpty else { return Array(repeating: 0, count: Self.bars) }
        let size = max(1, clip.samples.count / Self.bars)
        let rms = (0..<Self.bars).map { bar in
            let slice = clip.samples[min(bar * size, clip.samples.count)..<min((bar + 1) * size, clip.samples.count)]
            return slice.isEmpty ? 0 : CGFloat((slice.reduce(0) { $0 + $1 * $1 } / Float(slice.count)).squareRoot())
        }
        let peak = max(rms.max() ?? 0, 0.0001)
        return rms.map { $0 / peak }
    }

    var body: some View {
        HStack(alignment: .center, spacing: 2) {
            ForEach(Array(levels.enumerated()), id: \.offset) { _, level in
                Capsule()
                    .fill(SbuTheme.inkMuted)
                    .frame(maxWidth: .infinity)
                    .frame(height: max(2, level * SbuTheme.gridCell * 2))
            }
        }
        .frame(height: SbuTheme.gridCell * 2)
        .accessibilityHidden(true)
    }
}

#Preview("Light") {
    Waveform(clip: AudioClip(samples: (0..<16_000).map { Float(sin(Double($0) / 900)) * Float($0 % 800) / 800 }, sampleRate: 16_000))
        .padding(SbuTheme.space4)
        .sbuPaper()
}

#Preview("Dark") {
    Waveform(clip: nil)
        .padding(SbuTheme.space4)
        .sbuPaper()
        .preferredColorScheme(.dark)
}
