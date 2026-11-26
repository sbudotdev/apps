import SbuKit
import SwiftUI

/// A set and how much of it the collection holds: "Il Primo Capitolo  41/216", marked full when complete.
struct SetCompletionRow: View {
    let completion: SetCompletion

    var body: some View {
        let isComplete = completion.owned >= completion.cardSet.cardCount
        HStack(spacing: SbuTheme.space2) {
            SbuRowMark(filled: isComplete)
            Text(completion.cardSet.name)
            Spacer()
            Text("\(completion.owned.formatted())/\(completion.cardSet.cardCount.formatted())")
                .monospacedDigit()
                .foregroundStyle(SbuTheme.inkMuted)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(completion.cardSet.name): \(completion.owned) di \(completion.cardSet.cardCount)\(isComplete ? String(localized: ", completo") : "")"))
    }
}

#Preview("Light") {
    SetCompletionRow(completion: SetCompletion(cardSet: CardSet(code: "1", name: "Il Primo Capitolo", cardCount: 216), owned: 41))
        .padding()
}

#Preview("Dark") {
    SetCompletionRow(completion: SetCompletion(cardSet: CardSet(code: "1", name: "Il Primo Capitolo", cardCount: 216), owned: 216))
        .padding()
        .preferredColorScheme(.dark)
}
