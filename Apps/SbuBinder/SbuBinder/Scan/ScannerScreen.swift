import SbuKit
import SwiftData
import SwiftUI

/// Full screen camera: frame a card, confirm it (or let burst mode save it), next card.
struct ScannerScreen: View {
    @State var model: ScanModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var body: some View {
        ZStack {
            camera
                .ignoresSafeArea()
            VStack(spacing: SbuTheme.space3) {
                controls
                Spacer()
                if let proposal = model.proposal {
                    ProposalPanel(proposal: proposal, finish: finishName, confirm: model.confirm, reject: model.reject)
                } else {
                    SessionPanel(model: model, finish: finishName)
                }
            }
            .padding(SbuTheme.space4)
        }
        .sbuHaptic(.dot, trigger: model.savedCount)
        .task { await model.appear() }
        .onDisappear { model.disappear() }
    }

    @ViewBuilder
    private var camera: some View {
        switch model.state {
        case .running:
            CameraPreview(session: model.session)
        case .denied:
            message("Sbu Binder non può usare la fotocamera. Puoi permetterlo nelle Impostazioni.") {
                Button("Apri Impostazioni") {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                .buttonStyle(SbuButtonStyle(.primary))
            }
        case .unavailable where model.isDemo:
            message("Tocca per leggere una carta di prova.") {
                Button("Leggi la carta", action: model.proposeDemoCard)
                    .buttonStyle(SbuButtonStyle(.primary))
                    .accessibilityIdentifier("demoRead")
            }
        case .unavailable:
            message("La fotocamera non è disponibile. Puoi aggiungere le carte cercandole per nome.") { EmptyView() }
        case .idle:
            SbuTheme.paper
        }
    }

    private func message(_ text: LocalizedStringKey, @ViewBuilder action: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: SbuTheme.space4) {
            Text(text)
                .font(.body)
                .foregroundStyle(SbuTheme.ink)
            action()
        }
        .padding(SbuTheme.space6)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .sbuPaper(grid: true)
    }

    private var controls: some View {
        HStack(spacing: SbuTheme.space2) {
            Button("Chiudi", systemImage: "xmark") { dismiss() }
            Spacer()
            Picker("Modalità", selection: $model.mode) {
                Text("Conferma").tag(ScanModel.Mode.confirm)
                Text("Raffica").tag(ScanModel.Mode.burst)
            }
            .pickerStyle(.segmented)
            .fixedSize()
            Spacer()
            Button(model.isTorchOn ? "Spegni la luce" : "Accendi la luce", systemImage: model.isTorchOn ? "flashlight.on.fill" : "flashlight.off.fill") {
                model.toggleTorch()
            }
            .disabled(model.state != .running)
        }
        .labelStyle(.iconOnly)
        .buttonStyle(.bordered)
        .buttonBorderShape(.circle)
        .tint(SbuTheme.ink)
        .padding(SbuTheme.space2)
        .background(SbuTheme.paper.opacity(0.92), in: .rect(cornerRadius: SbuTheme.radiusCard))
    }

    private func finishName(_ id: String) -> String {
        model.library.pack.finishes.first { $0.id == id }.map { String(localized: $0.label) } ?? id
    }
}

#Preview("Light") {
    ScannerScreen(model: ScanModel(library: Library(), collection: .preview, store: CollectionStore(context: ModelContainer.preview.mainContext), isDemo: true))
        .modelContainer(.preview)
        .environment(Library())
}

#Preview("Dark") {
    ScannerScreen(model: ScanModel(library: Library(), collection: .preview, store: CollectionStore(context: ModelContainer.preview.mainContext), isDemo: true))
        .modelContainer(.preview)
        .environment(Library())
        .preferredColorScheme(.dark)
}
