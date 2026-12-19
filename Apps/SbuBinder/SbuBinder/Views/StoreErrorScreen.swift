import SbuKit
import SwiftUI

/// Shown instead of an empty binder when the collection cannot be opened: nothing was deleted.
struct StoreErrorScreen: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SbuTheme.space4) {
                Text("Non riesco ad aprire la tua collezione")
                    .font(.title2.bold())
                    .accessibilityAddTraits(.isHeader)
                Text("Le carte sono ancora su questo iPhone. Non eliminare l'app. Libera spazio sull'iPhone, poi chiudi e riapri l'app, oppure installa l'aggiornamento più recente.")
            }
            .foregroundStyle(SbuTheme.ink)
            .padding(SbuTheme.space4)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(SbuTheme.paper)
    }
}

#Preview("Light") { StoreErrorScreen() }
#Preview("Dark") { StoreErrorScreen().preferredColorScheme(.dark) }
