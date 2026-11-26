import SbuKit
import SwiftUI

/// "È questa?": the card read, to save with a tap, or up to three when the line or the illustration
/// leave a doubt.
struct ProposalPanel: View {
    let proposal: ScanModel.Proposal
    let finish: (String) -> String
    let confirm: (String) -> Void
    let reject: () -> Void
    @Environment(Library.self) private var library

    var body: some View {
        let cards = library.catalog?.cards(ids: proposal.candidates.prefix(3)) ?? []
        VStack(alignment: .leading, spacing: SbuTheme.space3) {
            Text(cards.count > 1 ? "Quale di queste?" : "È questa?")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            ForEach(cards) { card in
                Button { confirm(card.id) } label: {
                    HStack(spacing: SbuTheme.space3) {
                        CardThumbnail(cardID: card.id, width: cards.count > 1 ? 48 : 96)
                        VStack(alignment: .leading, spacing: SbuTheme.space1) {
                            Text(card.name)
                                .font(.title3.weight(.semibold))
                            if let version = card.version {
                                Text(version)
                            }
                            Text("\(library.setName(card.setCode)) · \(card.number.formatted()) · \(LanguageName.of(proposal.language))")
                                .font(.footnote)
                                .foregroundStyle(SbuTheme.inkMuted)
                        }
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        Spacer()
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityHint(Text("Salva la carta"))
            }
            // Stacked: side by side, "No, un'altra" clips at the larger text sizes.
            VStack(spacing: SbuTheme.space2) {
                if cards.count == 1, let card = cards.first {
                    Button("Salva") { confirm(card.id) }
                        .buttonStyle(SbuButtonStyle(.primary))
                        .accessibilityIdentifier("save")
                }
                Button("No, un'altra", action: reject)
                    .buttonStyle(SbuButtonStyle(.secondary))
            }
        }
        // Its own height whatever the camera above: the bottom panel never squeezes its text.
        .fixedSize(horizontal: false, vertical: true)
        .padding(SbuTheme.space4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SbuTheme.paper, in: .rect(cornerRadius: SbuTheme.radiusCard))
    }
}

#Preview("Light") {
    ProposalPanel(proposal: .init(candidates: ["1"], language: "it"), finish: { $0 }, confirm: { _ in }, reject: {})
        .padding()
        .environment(Library())
}

#Preview("Dark") {
    ProposalPanel(proposal: .init(candidates: ["1433", "1663"], language: "en"), finish: { $0 }, confirm: { _ in }, reject: {})
        .padding()
        .environment(Library())
        .preferredColorScheme(.dark)
}
