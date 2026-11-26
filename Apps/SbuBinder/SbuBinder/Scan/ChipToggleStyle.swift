import SbuKit
import SwiftUI

/// A toggle as a pill over the camera: paper when off, ink when on, so it reads on any picture.
struct ChipToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button { configuration.isOn.toggle() } label: {
            configuration.label
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(configuration.isOn ? SbuTheme.paper : SbuTheme.ink)
                .padding(.horizontal, SbuTheme.space4)
                .frame(minHeight: SbuTheme.controlRoundSm)
                .background(configuration.isOn ? SbuTheme.ink : SbuTheme.paper, in: .capsule)
                .overlay { Capsule().strokeBorder(SbuTheme.paper, lineWidth: configuration.isOn ? 2 : 0) }
                .fixedSize()
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation { Toggle(isOn: configuration.$isOn) { configuration.label } }
    }
}
