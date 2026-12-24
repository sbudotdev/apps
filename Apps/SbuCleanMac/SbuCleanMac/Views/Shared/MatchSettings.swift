import SbuKit
import SwiftUI

/// How alike two photos must be to be grouped: the level and the time gap.
///
/// Moving either regroups what the last search found, at once, without searching again.
struct MatchSettings: View {
    @Environment(CleanModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: SbuTheme.space3) {
            Text("Quanto simili")
                .font(SbuTheme.headline)
            Slider(value: $model.level, in: 0...1) {
                Text("Quanto simili")
            } minimumValueLabel: {
                Text("Identiche")
                    .font(SbuTheme.footnote)
                    .foregroundStyle(SbuTheme.inkMuted)
            } maximumValueLabel: {
                Text("Simili")
                    .font(SbuTheme.footnote)
                    .foregroundStyle(SbuTheme.inkMuted)
            }
            .labelsHidden()
            .accessibilityValue(Text(model.level, format: .percent.precision(.fractionLength(0))))

            Toggle("Solo foto scattate a poca distanza", isOn: $model.gap.isOn)
                .toggleStyle(SbuToggleStyle())
            Stepper(value: $model.gap.seconds, in: TimeGap.secondsRange) {
                Text("Entro \(model.gap.seconds) secondi")
                    .monospacedDigit()
            }
            Toggle("Per le schermate vale sempre", isOn: $model.gap.holdsForScreenshots)
                .toggleStyle(SbuToggleStyle())
        }
        .font(SbuTheme.body)
        .foregroundStyle(SbuTheme.ink)
    }
}

#Preview("Light") {
    MatchSettings()
        .environment(CleanModel.preview)
        .frame(width: 320)
        .padding()
}

#Preview("Dark") {
    MatchSettings()
        .environment(CleanModel.preview)
        .frame(width: 320)
        .padding()
        .preferredColorScheme(.dark)
}
