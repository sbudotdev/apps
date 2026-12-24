import SbuKit
import SwiftUI

/// The disc at the centre of the map: the current folder and its size. A click on it goes up.
struct CentreLabel: View {
    let name: String
    let size: String
    let canGoUp: Bool

    var body: some View {
        VStack(spacing: SbuTheme.space1) {
            if canGoUp {
                Image(systemName: "arrow.up")
                    .fontWeight(.medium)
                    .foregroundStyle(SbuTheme.inkMuted)
            }
            Text(verbatim: name)
                .font(SbuTheme.headline)
                .foregroundStyle(SbuTheme.ink)
                .lineLimit(2)
                .truncationMode(.middle)
                .multilineTextAlignment(.center)
            Text(verbatim: size)
                .font(SbuTheme.subheadline)
                .monospacedDigit()
                .foregroundStyle(SbuTheme.inkMuted)
        }
        .minimumScaleFactor(0.7)
    }
}

#Preview("Light") {
    CentreLabel(name: "giulia", size: "169,96 GB", canGoUp: true)
        .padding()
}

#Preview("Dark") {
    CentreLabel(name: "giulia", size: "169,96 GB", canGoUp: true)
        .padding()
        .preferredColorScheme(.dark)
}
