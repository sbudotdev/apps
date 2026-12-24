import SbuKit
import SwiftUI

/// A 1 px `line` rule between the bands of the map.
struct Hairline: View {
    var body: some View {
        Rectangle()
            .fill(SbuTheme.line)
            .frame(height: SbuTheme.hairline)
            .accessibilityHidden(true)
    }
}

#Preview("Light") {
    Hairline()
        .padding()
}

#Preview("Dark") {
    Hairline()
        .padding()
        .preferredColorScheme(.dark)
}
