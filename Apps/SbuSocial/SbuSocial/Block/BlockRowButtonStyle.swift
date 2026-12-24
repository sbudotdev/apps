import SbuKit
import SwiftUI

/// A text row of a Blocco card: the whole width is the target, 44 pt tall or more.
struct BlockRowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(.tint)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, SbuTheme.space3)
            .contentShape(.rect)
            .opacity(configuration.isPressed ? 0.5 : 1)
    }
}

extension View {
    /// The row style, with the target reaching into the card's spacing so the rows stay where they are.
    func blockRow() -> some View {
        buttonStyle(BlockRowButtonStyle())
            .padding(.vertical, -SbuTheme.space3)
    }
}
