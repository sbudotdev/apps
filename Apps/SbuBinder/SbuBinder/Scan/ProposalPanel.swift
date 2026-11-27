import SbuKit
import SwiftUI

/// "È questa?": the card read, to save with a tap, or up to three when the line or the illustration
/// leave a doubt. Foil changes the finish of this card only.
struct ProposalPanel: View {
    let proposal: ScanModel.Proposal
    @Binding var isFoil: Bool
    let confirm: (String) -> Void
    let reject: () -> Void
    @Environment(Library.self) private var library

    var body: some View {
        let cards = library.catalog?.cards(ids: proposal.candidates.prefix(3)) ?? []
        VStack(alignment: .leading, spacing: SbuTheme.space3) {
            HStack(alignment: .firstTextBaseline) {
                Text(cards.count > 1 ? "Quale di queste?" : "È questa?")
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Toggle("Foil", isOn: $isFoil)
                    .toggleStyle(.button)
                    .buttonStyle(.bordered)
                    .tint(SbuTheme.ink)
                    .fixedSize()
                    .accessibilityIdentifier("proposalFoil")
            }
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
                            Text(LocalizedStringKey(card.rarity))
                                .font(.footnote.weight(.semibold))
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
            HStack(spacing: SbuTheme.space2) {
                if cards.count == 1, let card = cards.first {
                    Button("Salva") { confirm(card.id) }
                        .buttonStyle(SbuButtonStyle(.primary))
                        .accessibilityIdentifier("save")
                }
                Button("No", action: reject)
                    .buttonStyle(.bordered)
                    .tint(SbuTheme.ink)
                    .controlSize(.large)
                    .fixedSize()
                    .accessibilityHint(Text("Cerca un'altra carta"))
            }
        }
        .padding(SbuTheme.space4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SbuTheme.paper, in: .rect(cornerRadius: SbuTheme.radiusCard))
        // Its own height whatever the camera above: the panel never squeezes its text.
        .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview("Light") {
    ProposalPanel(proposal: .init(candidates: ["1"], language: "it", finish: "normal"), isFoil: .constant(false), confirm: { _ in }, reject: {})
        .padding()
        .environment(Library())
}

#Preview("Dark") {
    ProposalPanel(proposal: .init(candidates: ["1433", "1663"], language: "en", finish: "foil"), isFoil: .constant(true), confirm: { _ in }, reject: {})
        .padding()
        .environment(Library())
        .preferredColorScheme(.dark)
}
