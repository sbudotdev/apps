import SbuKit
import SwiftUI

/// Where to put the card: a card-shaped window in a light scrim over the camera. Dashed while it looks,
/// solid once a card is in view.
struct CardFrameGuide: View {
    let aspectRatio: CGFloat
    let seesCard: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            let window = Self.window(in: proxy.size, aspectRatio: aspectRatio)
            let size = window.size
            let corner = size.width * 0.045
            ZStack {
                // The scrim dims the table, not the card: the window is cut out with even-odd fill.
                Path { path in
                    path.addRect(CGRect(origin: .zero, size: proxy.size))
                    path.addRoundedRect(in: window, cornerSize: CGSize(width: corner, height: corner))
                }
                .fill(SbuTheme.ink.opacity(0.35), style: FillStyle(eoFill: true))
                RoundedRectangle(cornerRadius: corner)
                    .stroke(SbuTheme.paper, style: StrokeStyle(lineWidth: seesCard ? 3 : 2, dash: seesCard ? [] : [10, 8]))
                    .frame(width: size.width, height: size.height)
                    .position(x: window.midX, y: window.midY)
                    .animation(SbuMotion.animation(SbuMotion.short, reduceMotion: reduceMotion), value: seesCard)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// The card-shaped window, a little above the middle to leave room for the panel under it.
    static func window(in size: CGSize, aspectRatio: CGFloat) -> CGRect {
        let width = min(size.width * 0.74, size.height * 0.62 * aspectRatio)
        let height = width / aspectRatio
        return CGRect(x: (size.width - width) / 2, y: (size.height - height) / 2 - SbuTheme.space8, width: width, height: height)
    }
}

#Preview("Light") {
    CardFrameGuide(aspectRatio: 63 / 88, seesCard: false)
        .background(Color.gray)
}

#Preview("Dark") {
    CardFrameGuide(aspectRatio: 63 / 88, seesCard: true)
        .background(Color.gray)
        .preferredColorScheme(.dark)
}
