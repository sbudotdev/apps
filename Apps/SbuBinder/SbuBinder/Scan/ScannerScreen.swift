import SbuKit
import SwiftData
import SwiftUI

/// Full screen camera: the card goes in the frame, "È questa?" or burst saves it, the strip shows what is in.
struct ScannerScreen: View {
    @State var model: ScanModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var body: some View {
        ZStack {
            camera
                .ignoresSafeArea()
            if model.state == .running || model.isDemo {
                CardFrameGuide(aspectRatio: model.library.pack.cardAspectRatio, seesCard: model.seesCard || model.proposal != nil)
                    .ignoresSafeArea()
            }
            VStack(spacing: SbuTheme.space3) {
                ScanControls(model: model, close: { dismiss() })
                Spacer()
                if let proposal = model.proposal {
                    ProposalPanel(proposal: proposal, confirm: model.confirm, reject: model.reject)
                } else {
                    if model.isDemo && model.state != .running {
                        Button("Leggi una carta di prova", action: model.proposeDemoCard)
                            .buttonStyle(SbuButtonStyle(.primary))
                            .accessibilityIdentifier("demoRead")
                    }
                    ScanTray(model: model)
                }
            }
            .padding(SbuTheme.space4)
        }
        .background(SbuTheme.ink)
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
        case .unavailable where !model.isDemo:
            message("La fotocamera non è disponibile. Puoi aggiungere le carte cercandole per nome.") { EmptyView() }
        case .unavailable, .idle:
            // The demo camera (screenshots, UI tests) and the moment before the camera starts.
            SbuTheme.inkMuted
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
