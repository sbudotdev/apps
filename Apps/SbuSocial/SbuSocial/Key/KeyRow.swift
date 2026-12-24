import SbuKit
import SwiftUI

/// The row in Blocco that opens the Chiave screen and says whether a key is paired.
struct KeyRow: View {
    let shield: ShieldModel

    var body: some View {
        NavigationLink {
            KeyView(shield: shield)
        } label: {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: SbuTheme.space2) {
                    Text("Chiave")
                    Spacer()
                    status
                    chevron
                }
                HStack(spacing: SbuTheme.space2) {
                    VStack(alignment: .leading, spacing: SbuTheme.space1) {
                        Text("Chiave")
                        status
                    }
                    Spacer()
                    chevron
                }
            }
        }
        .blockRow()
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("key-row")
    }

    private var status: some View {
        HStack(alignment: .firstTextBaseline, spacing: SbuTheme.space2) {
            SbuRowMark(filled: shield.settings.hasKey)
            Text(shield.settings.hasKey ? "Abbinata" : "Nessuna")
                .foregroundStyle(SbuTheme.inkMuted)
        }
    }

    private var chevron: some View {
        Image(systemName: "chevron.right")
            .font(SbuTheme.footnote.weight(.medium))
            .foregroundStyle(SbuTheme.inkMuted)
            .accessibilityHidden(true)
    }
}

#Preview("Light") {
    NavigationStack {
        KeyRow(shield: ShieldModel(defaults: UserDefaults(suiteName: "preview")!, reader: FakeKeyReader(tags: [])))
            .padding()
    }
}

#Preview("Dark") {
    NavigationStack {
        KeyRow(shield: ShieldModel(defaults: UserDefaults(suiteName: "preview")!, reader: FakeKeyReader(tags: [])))
            .padding()
    }
    .preferredColorScheme(.dark)
}
