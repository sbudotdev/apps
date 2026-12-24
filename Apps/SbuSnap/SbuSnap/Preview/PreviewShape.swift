import SbuKit
import SwiftUI

/// The rectangle that shows where the window will go: ink, no colour.
struct PreviewShape: View {
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: SbuTheme.radiusCard)
        shape
            .fill(SbuTheme.ink.opacity(SbuTheme.motionBeatOpacity / 2))
            .overlay { shape.strokeBorder(SbuTheme.ink, lineWidth: SbuTheme.hairline) }
            .padding(SbuTheme.space1)
            .accessibilityHidden(true)
    }
}

#Preview("Light") {
    PreviewShape()
        .frame(width: 320, height: 200)
}

#Preview("Dark") {
    PreviewShape()
        .frame(width: 320, height: 200)
        .preferredColorScheme(.dark)
}
