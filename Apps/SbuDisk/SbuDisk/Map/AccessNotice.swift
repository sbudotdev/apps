import AppKit
import SbuKit
import SwiftUI

/// Why some space has no name, and the way to give Sbu Disk the permission to read it.
struct AccessNotice: View {
    @Environment(DiskModel.self) private var model

    // ponytail: literal URL, always valid.
    private static let fullDiskAccess = URL(string: "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_AllFiles")!

    var body: some View {
        HStack(alignment: .center, spacing: SbuTheme.space3) {
            Image(systemName: "lock")
                .fontWeight(.medium)
                .foregroundStyle(SbuTheme.inkMuted)
                .accessibilityHidden(true)
            Text("Una parte del disco non si può leggere: cartelle protette da macOS, istantanee locali, altri utenti. Dai a Sbu Disk l'accesso completo al disco in Impostazioni di Sistema, poi analizza di nuovo.")
                .font(SbuTheme.footnote)
                .foregroundStyle(SbuTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: SbuTheme.space2)
            Button("Apri Impostazioni") { NSWorkspace.shared.open(Self.fullDiskAccess) }
            Button("Analizza di nuovo", action: model.analyzeAgain)
        }
        .padding(.horizontal, SbuTheme.space4)
        .padding(.vertical, SbuTheme.space2)
        .background(SbuTheme.surfaceRaised)
    }
}

#Preview("Light") {
    AccessNotice()
        .environment(DiskModel.preview())
        .environment(DiskSettings())
}

#Preview("Dark") {
    AccessNotice()
        .environment(DiskModel.preview())
        .environment(DiskSettings())
        .preferredColorScheme(.dark)
}
