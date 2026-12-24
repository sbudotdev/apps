import SbuKit
import SwiftUI

/// The text of one licence, to read and close.
struct LicenseSheet: View {
    let text: String

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .trailing, spacing: SbuTheme.space3) {
            ScrollView {
                Text(text)
                    .font(SbuTheme.footnote)
                    .foregroundStyle(SbuTheme.ink)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button("Chiudi") { dismiss() }
                .keyboardShortcut(.defaultAction)
        }
        .padding(SbuTheme.space5)
        .frame(width: SbuTheme.gridCell * 22, height: SbuTheme.gridCell * 20)
    }
}

#Preview("Light") {
    LicenseSheet(text: "SIL OPEN FONT LICENSE Version 1.1")
}

#Preview("Dark") {
    LicenseSheet(text: "SIL OPEN FONT LICENSE Version 1.1")
        .preferredColorScheme(.dark)
}
