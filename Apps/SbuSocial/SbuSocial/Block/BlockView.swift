import FamilyControls
import SbuKit
import SwiftUI

/// The Blocco tab: how many native apps the Shield covers, the switch, the app picker and focus,
/// or the one way to open it while it is locked with the Chiave.
/// Screen Time is asked for only when you first choose the apps.
struct BlockView: View {
    @Environment(ShieldModel.self) private var shield
    @State private var isPicking = false
    @State private var picked = FamilyActivitySelection()
    @State private var isClosing = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SbuTheme.space6) {
                SbuScreenTitle("Blocco", cartiglio: Cartiglio.today)
                // The empty state never hides a lock: a lock always has its way to open on screen.
                if shield.settings.selection == FamilyActivitySelection(), !shield.settings.isKeyLocked {
                    SbuEmpty(sentence: "Scegli le app da schermare: le apri qui, senza video brevi.") {
                        Button("Scegli le app", action: pick)
                    }
                } else {
                    SbuFigure(value: shield.settings.appCount.formatted(), fullStop: shield.settings.isOn ? .set : .waiting,
                              context: Text("app schermate"))
                        .sbuClosure($isClosing, word: "Chiuso")
                    if shield.settings.isKeyLocked {
                        // What cannot be used while locked is not shown.
                        KeyLockedCard(shield: shield)
                    } else {
                        ShieldControls(shield: shield, pick: pick)
                        FocusCard(shield: shield)
                    }
                }
            }
            .padding(SbuTheme.space4)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .sbuPaper(grid: true)
        .familyActivityPicker(isPresented: $isPicking, selection: $picked)
        .onChange(of: isPicking) {
            if !isPicking { shield.choose(picked) }
        }
        .onChange(of: shield.lockEvents) {
            isClosing = true
        }
    }

    private func pick() {
        Task {
            guard await shield.authorize() else { return }
            picked = shield.settings.selection
            isPicking = true
        }
    }
}

#Preview("Light") {
    NavigationStack {
        BlockView()
    }
    .environment(ShieldModel(defaults: UserDefaults(suiteName: "preview")!))
}

#Preview("Dark") {
    NavigationStack {
        BlockView()
    }
    .environment(ShieldModel(defaults: UserDefaults(suiteName: "preview")!))
    .preferredColorScheme(.dark)
}
