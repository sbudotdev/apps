import SbuKit
import SwiftUI

/// Blocco while the Shield is locked with the Chiave: the state, since when, and the one way to open it.
struct KeyLockedCard: View {
    let shield: ShieldModel

    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space4) {
            VStack(alignment: .leading, spacing: SbuTheme.space1) {
                HStack(alignment: .firstTextBaseline, spacing: SbuTheme.space2) {
                    SbuRowMark(filled: true)
                    Text("Chiuso a chiave")
                }
                if let since = shield.settings.keyLockedSince {
                    KeyLockedSince(since: since)
                }
            }
            .accessibilityElement(children: .combine)
            if shield.isKeyAvailable {
                Divider()
                Button("Apri con la chiave", action: unlock)
                    .blockRow()
                KeyNoticeText(notice: shield.keyNotice)
            }
            Divider()
            KeyRow(shield: shield)
        }
        .blockCard()
    }

    private func unlock() {
        Task { await shield.unlockWithKey() }
    }
}

#Preview("Light") {
    NavigationStack {
        KeyLockedCard(shield: .previewLocked)
            .padding()
    }
}

#Preview("Dark") {
    NavigationStack {
        KeyLockedCard(shield: .previewLocked)
            .padding()
    }
    .preferredColorScheme(.dark)
}
