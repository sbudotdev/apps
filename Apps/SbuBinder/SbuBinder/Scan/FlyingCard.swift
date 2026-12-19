import SbuKit
import SwiftUI

/// The card just saved, shrinking from the frame into the counter, so the eye follows it into the
/// session. With Reduce Motion it does not move: it is simply gone.
struct FlyingCard: View {
    let cardID: String
    let from: CGRect
    let to: CGPoint
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasLanded = false

    var body: some View {
        CardThumbnail(cardID: cardID, width: from.width)
            .scaleEffect(hasLanded ? 0.12 : 1)
            .opacity(hasLanded ? 0 : 1)
            .position(hasLanded ? to : CGPoint(x: from.midX, y: from.midY))
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .onAppear {
                withAnimation(SbuMotion.animation(SbuMotion.base, reduceMotion: reduceMotion)) { hasLanded = true }
            }
    }
}

#Preview("Light") {
    FlyingCard(cardID: "1", from: CGRect(x: 60, y: 120, width: 260, height: 363), to: CGPoint(x: 60, y: 700))
        .environment(Library())
}

#Preview("Dark") {
    FlyingCard(cardID: "1", from: CGRect(x: 60, y: 120, width: 260, height: 363), to: CGPoint(x: 60, y: 700))
        .environment(Library())
        .preferredColorScheme(.dark)
}
