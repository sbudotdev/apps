import SbuKit
import SwiftUI

/// The white card with a hairline border that holds each group of controls in Blocco.
private struct BlockCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(SbuTheme.body)
            // A label that wraps at the larger text sizes stays on the leading edge.
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(SbuTheme.space4)
            .background(SbuTheme.surfaceRaised, in: .rect(cornerRadius: SbuTheme.radiusCard))
            .overlay {
                RoundedRectangle(cornerRadius: SbuTheme.radiusCard)
                    .strokeBorder(SbuTheme.line, lineWidth: SbuTheme.hairline)
            }
    }
}

extension View {
    func blockCard() -> some View {
        modifier(BlockCard())
    }
}
