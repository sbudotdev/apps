import SbuKit
import SwiftUI

/// Settings, Scorciatoie: one recorder per command.
struct ShortcutSettings: View {
    @Environment(SnapModel.self) private var model
    @State private var recorder = ShortcutRecorder()
    @State private var isConfirmingReset = false

    var body: some View {
        Form {
            Section {
                Text("Fai clic su una scorciatoia e premi i nuovi tasti. Esc lascia quella di prima.")
                    .font(SbuTheme.footnote)
                    .foregroundStyle(SbuTheme.inkMuted)
            }
            ForEach(CommandGroup.allCases) { group in
                Section {
                    ForEach(group.commands) { ShortcutRow(command: $0) }
                } header: {
                    Text(group.title)
                }
            }
            Section {
                Button("Ripristina i predefiniti", role: .destructive) { isConfirmingReset = true }
                    .foregroundStyle(SbuTheme.danger)
            }
        }
        .formStyle(.grouped)
        .environment(recorder)
        .onDisappear(perform: recorder.stop)
        .confirmationDialog("Ripristinare le scorciatoie predefinite?", isPresented: $isConfirmingReset) {
            Button("Ripristina", role: .destructive) {
                recorder.stop()
                recorder.clearIssues()
                model.resetShortcuts()
            }
        } message: {
            Text("Le scorciatoie che hai cambiato tornano come all'inizio.")
        }
    }
}

// The previews stand on the fakes, which a release build does not carry.
#if DEBUG
#Preview("Light") {
    ShortcutSettings()
        .environment(SnapModel.preview)
}

#Preview("Dark") {
    ShortcutSettings()
        .environment(SnapModel.preview)
        .preferredColorScheme(.dark)
}
#endif
