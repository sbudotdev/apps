import SbuKit
import SwiftUI

/// The promises, the licences of the two typefaces, and the way to sbu.dev.
struct AboutSection: View {
    var body: some View {
        Section {
            Text("Nessun abbonamento · nessun acquisto in-app · nessun account · nessuna pubblicità · nessun tracking · dati solo sul Mac")
                .font(SbuTheme.footnote)
                .foregroundStyle(SbuTheme.inkMuted)
            DisclosureGroup("Licenze") {
                ForEach(FontLicense.allCases) { license in
                    VStack(alignment: .leading, spacing: SbuTheme.space1) {
                        Text(verbatim: license.name)
                            .font(SbuTheme.headline)
                        Text(verbatim: license.text)
                            .font(SbuTheme.footnote)
                            .foregroundStyle(SbuTheme.inkMuted)
                            .textSelection(.enabled)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            if let site = URL(string: "https://sbu.dev") {
                Link(destination: site) {
                    Text(verbatim: "sbu.dev")
                        .foregroundStyle(SbuTheme.ink)
                        .underline()
                }
            }
        } header: {
            Text(verbatim: "Sbu Snap \(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "")")
        }
    }
}

#Preview("Light") {
    Form { AboutSection() }
        .formStyle(.grouped)
}

#Preview("Dark") {
    Form { AboutSection() }
        .formStyle(.grouped)
        .preferredColorScheme(.dark)
}
