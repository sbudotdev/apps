import SbuKit
import SwiftUI

/// Settings, Bordi: dragging on or off, which edges answer, the pause between two displays.
struct EdgeSettingsView: View {
    @Environment(SnapModel.self) private var model

    var body: some View {
        @Bindable var model = model
        Form {
            Section {
                Toggle(isOn: $model.edges.isOn) {
                    Text("Trascina ai bordi")
                    Text("Trascina una finestra dalla barra del titolo fino al bordo dello schermo. Un rettangolo mostra dove andrà.")
                }
            }
            Section {
                Toggle(isOn: $model.edges.left) {
                    Text("Bordo sinistro")
                    Text("Metà sinistra")
                }
                Toggle(isOn: $model.edges.right) {
                    Text("Bordo destro")
                    Text("Metà destra")
                }
                Toggle(isOn: $model.edges.top) {
                    Text("Bordo in alto")
                    Text("Tutto lo schermo")
                }
                Toggle(isOn: $model.edges.bottom) {
                    Text("Bordo in basso")
                    Text("Un terzo. Scorri lungo il bordo per due terzi. Sugli schermi molto larghi, un sesto.")
                }
                Toggle(isOn: $model.edges.corners) {
                    Text("Angoli")
                    Text("Un quarto")
                }
            } header: {
                Text("Bordi")
            }
            .disabled(!model.edges.isOn)

            Section {
                LabeledContent {
                    Slider(value: $model.edges.sharedPause, in: EdgeSettings.sharedPauseRange, step: 0.1) {
                        Text("Pausa tra due schermi")
                    }
                    .labelsHidden()
                    .accessibilityValue(Text(pause))
                } label: {
                    Text("Pausa tra due schermi")
                    Text(pause)
                        .monospacedDigit()
                }
            } footer: {
                Text("Su un bordo in comune tra due schermi l'anteprima aspetta, così la finestra può passare dall'altra parte.")
            }
            .disabled(!model.edges.isOn)
        }
        .formStyle(.grouped)
    }

    private var pause: String {
        Measurement(value: model.edges.sharedPause, unit: UnitDuration.seconds)
            .formatted(.measurement(width: .wide, usage: .asProvided, numberFormatStyle: .number.precision(.fractionLength(1))))
    }
}

// The previews stand on the fakes, which a release build does not carry.
#if DEBUG
#Preview("Light") {
    EdgeSettingsView()
        .environment(SnapModel.preview)
}

#Preview("Dark") {
    EdgeSettingsView()
        .environment(SnapModel.preview)
        .preferredColorScheme(.dark)
}
#endif
