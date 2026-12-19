import SbuKit
import SwiftUI

/// One kind of copy saved in this session: the card, its language, foil or not, how many, and a button
/// that takes one back.
struct SessionRow: View {
    let row: SessionLog.Row
    let name: String
    let isFoil: Bool
    let remove: () -> Void

    var body: some View {
        HStack(spacing: SbuTheme.space3) {
            HStack(spacing: SbuTheme.space3) {
                CardThumbnail(cardID: row.copy.cardID, width: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text(name)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                    HStack(spacing: SbuTheme.space1) {
                        Text(LanguageName.of(row.copy.language))
                        if isFoil {
                            Image(systemName: "sparkles")
                                .fontWeight(.medium)
                        }
                    }
                    .font(.footnote)
                    .foregroundStyle(SbuTheme.inkMuted)
                }
                Spacer(minLength: SbuTheme.space2)
                Text("×\(row.quantity.formatted())")
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(isFoil ? "\(name), \(LanguageName.of(row.copy.language)), foil" : "\(name), \(LanguageName.of(row.copy.language))"))
            .accessibilityValue(Text("\(row.quantity) copie"))
            Button("Togli una copia di \(name)", systemImage: "minus.circle", action: remove)
                .labelStyle(.iconOnly)
                .font(.title3.weight(.medium))
                .frame(minWidth: SbuTheme.controlRoundSm, minHeight: SbuTheme.controlRoundSm)
                .contentShape(.rect)
                .buttonStyle(.borderless)
                .tint(SbuTheme.ink)
        }
    }
}

#Preview("Light") {
    SessionRow(row: .init(copy: CopyKey(game: "lorcana", cardID: "1", language: "it", finish: "foil"), quantity: 2), name: "Ariel", isFoil: true) {}
        .padding()
        .environment(Library())
}

#Preview("Dark") {
    SessionRow(row: .init(copy: CopyKey(game: "lorcana", cardID: "1", language: "en", finish: "normal"), quantity: 1), name: "Ariel", isFoil: false) {}
        .padding()
        .environment(Library())
        .preferredColorScheme(.dark)
}
