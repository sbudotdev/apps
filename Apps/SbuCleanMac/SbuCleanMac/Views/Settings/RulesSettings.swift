import SbuKit
import SwiftUI

/// The rules Auto Mark starts from: the same list that sits beside the results.
struct RulesSettings: View {
    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space3) {
            Text("In ogni gruppo Sbu Clean tiene una foto e segna le altre. La prima regola decide, le altre sciolgono i pareggi. Trascina per riordinare.")
                .font(SbuTheme.footnote)
                .foregroundStyle(SbuTheme.inkMuted)
                .fixedSize(horizontal: false, vertical: true)
            RulesList()
        }
        .frame(maxHeight: .infinity, alignment: .top)
    }
}

#Preview("Light") {
    RulesSettings()
        .environment(CleanModel.preview)
        .padding()
}

#Preview("Dark") {
    RulesSettings()
        .environment(CleanModel.preview)
        .padding()
        .preferredColorScheme(.dark)
}
