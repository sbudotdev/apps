import SbuKit
import SwiftUI

/// The top of the scanner: close, Foil and Raffica as two toggles the thumb reaches, and the light.
struct ScanControls: View {
    @Bindable var model: ScanModel
    let close: () -> Void

    var body: some View {
        HStack(spacing: SbuTheme.space2) {
            Button("Chiudi", systemImage: "xmark", action: close)
                .labelStyle(.iconOnly)
                .buttonBorderShape(.circle)
            Spacer()
            Toggle("Foil", isOn: $model.isFoil)
                .toggleStyle(ChipToggleStyle())
                .accessibilityIdentifier("foilToggle")
            Toggle("Raffica", isOn: isBurst)
                .toggleStyle(ChipToggleStyle())
                .accessibilityIdentifier("burstToggle")
            Spacer()
            Button(model.isTorchOn ? "Spegni la luce" : "Accendi la luce",
                   systemImage: model.isTorchOn ? "flashlight.on.fill" : "flashlight.off.fill", action: model.toggleTorch)
                .labelStyle(.iconOnly)
                .buttonBorderShape(.circle)
                .disabled(model.state != .running)
        }
        .buttonStyle(.borderedProminent)
        .tint(SbuTheme.paper)
        .foregroundStyle(SbuTheme.ink)
        .font(.subheadline.weight(.semibold))
    }

    private var isBurst: Binding<Bool> {
        Binding { model.mode == .burst } set: { model.mode = $0 ? .burst : .confirm }
    }
}
