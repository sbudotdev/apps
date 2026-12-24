import SbuKit
import SwiftUI

/// A row that answers to the pointer: raised under it, lined while pressed.
struct CommandRowStyle: ButtonStyle {
    var isHovered: Bool
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                configuration.isPressed ? SbuTheme.line : isHovered && isEnabled ? SbuTheme.surfaceRaised : .clear,
                in: .rect(cornerRadius: SbuTheme.radiusControl))
            .opacity(isEnabled ? 1 : SbuTheme.motionBeatOpacity)
    }
}
