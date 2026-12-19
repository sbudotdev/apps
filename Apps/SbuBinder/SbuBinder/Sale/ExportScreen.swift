import SbuKit
import SwiftData
import SwiftUI

/// First step of an export: which copies go, and where.
struct ExportScreen: View {
    private enum Scope: Hashable { case spares, everything }

    @Environment(Library.self) private var library
    @Environment(\.dismiss) private var dismiss
    @Query private var entries: [CollectionEntry]
    @AppStorage("copiesToKeep") private var copiesToKeep = 1
    @State private var scope = Scope.spares

    init() {}

    var body: some View {
        let going = holdings
        let copies = going.reduce(0) { $0 + $1.quantity }
        NavigationStack {
            List {
                Section {
                    Picker("Che cosa", selection: $scope) {
                        Text("Doppioni").tag(Scope.spares)
                        Text("Tutto").tag(Scope.everything)
                    }
                    .pickerStyle(.segmented)
                    if scope == .spares {
                        Stepper(value: $copiesToKeep, in: 1...4) {
                            LabeledContent("Copie da tenere", value: copiesToKeep.formatted())
                        }
                        .accessibilityIdentifier("copiesToKeep")
                    }
                } header: {
                    Text("Che cosa")
                } footer: {
                    Text("\(copies) copie da esportare")
                        .foregroundStyle(SbuTheme.inkMuted)
                        .accessibilityIdentifier("exportSummary")
                }
                Section {
                    Text("Cardmarket")
                } header: {
                    Text("Per dove")
                } footer: {
                    Text("Un file per espansione. Li carichi dal computer, con un'estensione del browser. Le carte restano nella collezione: le togli tu quando le hai vendute.")
                        .foregroundStyle(SbuTheme.inkMuted)
                }
            }
            .scrollContentBackground(.hidden)
            .background(SbuTheme.paper)
            .navigationTitle("Esporta")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annulla") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                NavigationLink("Continua") { PricesScreen(holdings: going, close: { dismiss() }) }
                    .buttonStyle(SbuButtonStyle(.primary))
                    .disabled(copies == 0)
                    .accessibilityIdentifier("continue")
                    .padding(SbuTheme.space4)
                    .background(SbuTheme.paper)
            }
        }
    }

    private var holdings: [Holding] {
        let all = entries.filter { $0.game == library.pack.id }.map(Holding.init)
        guard scope == .spares else { return all }
        return Spares.of(all, keeping: copiesToKeep, plainFinish: library.pack.finishes.first?.id ?? "", language: library.defaultLanguage)
    }
}

#Preview("Light") {
    ExportScreen()
        .modelContainer(.preview)
        .environment(Library())
}

#Preview("Dark") {
    ExportScreen()
        .modelContainer(.preview)
        .environment(Library())
        .preferredColorScheme(.dark)
}
