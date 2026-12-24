import SbuKit
import SwiftUI

/// The Auto Mark rules in order: a checkbox to switch each one off, drag to reorder, and the presets.
///
/// Changing anything here re-marks every group at once. Each row also moves with its menu and
/// with VoiceOver actions, for who cannot drag.
struct RulesList: View {
    @Environment(CleanModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: SbuTheme.space3) {
            List {
                ForEach($model.rules) { $setting in
                    Toggle(isOn: $setting.isOn) {
                        Text(setting.rule.title)
                            .font(SbuTheme.body)
                            .foregroundStyle(SbuTheme.ink)
                    }
                    .toggleStyle(SbuCheckboxStyle())
                    .contextMenu {
                        Button("Sposta su", systemImage: "arrow.up") { move(setting, by: -1) }
                        Button("Sposta giù", systemImage: "arrow.down") { move(setting, by: 1) }
                    }
                    .accessibilityAction(named: "Sposta su") { move(setting, by: -1) }
                    .accessibilityAction(named: "Sposta giù") { move(setting, by: 1) }
                }
                .onMove { model.rules.move(fromOffsets: $0, toOffset: $1) }
            }
            .listStyle(.inset)
            .scrollContentBackground(.hidden)
            .frame(minHeight: SbuTheme.gridCell * 10)

            Picker("Ordine pronto", selection: preset) {
                ForEach(RulePreset.allCases) { preset in
                    Text(preset.title).tag(RulePreset?.some(preset))
                }
                if RulePreset.matching(model.rules) == nil {
                    Text("Il tuo ordine").tag(RulePreset?.none)
                }
            }
        }
    }

    /// The preset in place; choosing one puts its order in.
    private var preset: Binding<RulePreset?> {
        Binding {
            RulePreset.matching(model.rules)
        } set: { preset in
            if let preset {
                model.apply(preset)
            }
        }
    }

    private func move(_ setting: RuleSetting, by offset: Int) {
        guard let index = model.rules.firstIndex(of: setting), model.rules.indices.contains(index + offset) else { return }

        model.rules.swapAt(index, index + offset)
    }
}

#Preview("Light") {
    RulesList()
        .environment(CleanModel.preview)
        .frame(width: 300)
        .padding()
}

#Preview("Dark") {
    RulesList()
        .environment(CleanModel.preview)
        .frame(width: 300)
        .padding()
        .preferredColorScheme(.dark)
}
