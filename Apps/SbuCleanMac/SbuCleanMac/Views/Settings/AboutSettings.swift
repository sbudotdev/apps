import SbuKit
import SwiftUI

/// What Sbu promises, the licences of the typefaces, and the way to sbu.dev.
struct AboutSettings: View {
    @State private var license: License?

    private struct License: Identifiable {
        let id: String
        let text: String
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space4) {
            Text("Sbu Clean fa una cosa sola: trova le foto doppie e simili e ti fa tenere la migliore.")
                .font(SbuTheme.body)
                .foregroundStyle(SbuTheme.ink)
            Text("Nessun abbonamento · nessun acquisto in-app · nessun account · nessuna pubblicità · nessun tracking · dati solo sul Mac")
                .font(SbuTheme.footnote)
                .foregroundStyle(SbuTheme.inkMuted)
            HStack(spacing: SbuTheme.space3) {
                Text("Licenze")
                    .font(SbuTheme.headline)
                    .foregroundStyle(SbuTheme.ink)
                Button(String("Bricolage Grotesque")) { show("BricolageGrotesque-OFL") }
                Button(String("IBM Plex Mono")) { show("IBMPlexMono-OFL") }
            }
            SbuFreeBadge(style: .footer)
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .sheet(item: $license) { license in
            LicenseSheet(text: license.text)
        }
    }

    private func show(_ name: String) {
        if let text = LicenseTexts.text(named: name) {
            license = License(id: name, text: text)
        }
    }
}

#Preview("Light") {
    AboutSettings()
        .padding()
        .frame(width: 480)
}

#Preview("Dark") {
    AboutSettings()
        .padding()
        .frame(width: 480)
        .preferredColorScheme(.dark)
}
