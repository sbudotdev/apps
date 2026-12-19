import SbuKit
import SwiftUI

/// A card in the binder grid: its picture, how many copies when more than one, and whether one is foil.
struct CardCell: View {
    let owned: OwnedCard
    let name: String

    var body: some View {
        CardThumbnail(cardID: owned.cardID, width: 104)
            .frame(maxWidth: .infinity)
            .overlay(alignment: .bottomTrailing) {
                if owned.hasFoil || owned.copies > 1 {
                    HStack(spacing: SbuTheme.space1) {
                        if owned.hasFoil {
                            Image(systemName: "sparkles")
                                .font(.caption2.weight(.medium))
                        }
                        if owned.copies > 1 {
                            Text("×\(owned.copies.formatted())")
                                .font(.caption.weight(.semibold))
                                .monospacedDigit()
                        }
                    }
                    .foregroundStyle(SbuTheme.paper)
                    .padding(.horizontal, SbuTheme.space2)
                    .padding(.vertical, 2)
                    .background(SbuTheme.ink, in: .rect(cornerRadius: SbuTheme.radiusControl))
                    .padding(SbuTheme.space1)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(label))
    }

    private var label: String {
        var parts = [name]
        if owned.copies > 1 { parts.append(String(localized: "\(owned.copies) copie")) }
        if owned.hasFoil { parts.append(String(localized: "foil")) }
        return parts.joined(separator: ", ")
    }
}

#Preview("Light") {
    CardCell(owned: OwnedCard(cardID: "1", setCode: "1", number: 1, copies: 2, hasFoil: true), name: "Ariel")
        .frame(width: 110)
        .padding()
        .environment(Library())
}

#Preview("Dark") {
    CardCell(owned: OwnedCard(cardID: "1", setCode: "1", number: 1, copies: 1, hasFoil: false), name: "Ariel")
        .frame(width: 110)
        .padding()
        .environment(Library())
        .preferredColorScheme(.dark)
}
