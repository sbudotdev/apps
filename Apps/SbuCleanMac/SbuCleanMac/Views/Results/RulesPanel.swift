import SbuKit
import SwiftUI

/// The rules beside the results: change them, or the level, and the marks change at once.
struct RulesPanel: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SbuTheme.space5) {
                VStack(alignment: .leading, spacing: SbuTheme.space1) {
                    Text("Cosa tenere")
                        .font(SbuTheme.headline)
                        .foregroundStyle(SbuTheme.ink)
                    Text("In ordine: la prima regola decide, le altre sciolgono i pareggi. Trascina per riordinare.")
                        .font(SbuTheme.footnote)
                        .foregroundStyle(SbuTheme.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                RulesList()
                Divider()
                MatchSettings()
            }
            .padding(SbuTheme.space4)
        }
        .background(SbuTheme.surfaceRaised)
    }
}

#Preview("Light") {
    RulesPanel()
        .environment(CleanModel.preview)
        .frame(width: 300, height: 640)
}

#Preview("Dark") {
    RulesPanel()
        .environment(CleanModel.preview)
        .frame(width: 300, height: 640)
        .preferredColorScheme(.dark)
}
