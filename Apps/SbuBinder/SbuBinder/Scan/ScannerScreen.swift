import SbuKit
import SwiftData
import SwiftUI

/// Full screen camera: the card goes in the frame, "È questa?" or burst saves it, the strip shows what is in.
struct ScannerScreen: View {
    @State var model: ScanModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The camera's own outline of the card, while it is looking; the frame takes over for "È questa?".
    private var outline: CardOutline? {
        model.proposal == nil ? model.outline : nil
    }

    var body: some View {
        ZStack {
            camera
                .ignoresSafeArea()
            if model.state == .running || model.isDemo {
                CardFrameGuide(aspectRatio: model.library.pack.cardAspectRatio, seesCard: model.seesCard || model.proposal != nil)
                    .ignoresSafeArea()
                    .opacity(outline == nil ? 1 : 0)
                    .animation(SbuMotion.animation(SbuMotion.short, reduceMotion: reduceMotion), value: outline == nil)
            }
            if let flight = model.flight {
                GeometryReader { proxy in
                    FlyingCard(cardID: flight.cardID,
                               from: CardFrameGuide.window(in: proxy.size, aspectRatio: model.library.pack.cardAspectRatio),
                               to: CGPoint(x: SbuTheme.space8 * 2, y: proxy.size.height - SbuTheme.space8 * 3))
                }
                .ignoresSafeArea()
                .id(flight.number)
            }
            VStack(spacing: SbuTheme.space3) {
                ScanControls(model: model, close: { dismiss() })
                Spacer()
                if let proposal = model.proposal {
                    ProposalPanel(proposal: proposal, isFoil: $model.isProposalFoil, language: $model.proposalLanguage, confirm: model.confirm, reject: model.reject)
                } else {
                    if model.isDemo && model.state != .running {
                        Button("Leggi una carta di prova", action: model.proposeDemoCard)
                            .buttonStyle(SbuButtonStyle(.primary))
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityIdentifier("demoRead")
                    }
                    ScanTray(model: model)
                }
            }
            .padding(SbuTheme.space4)
        }
        .background(SbuTheme.ink)
        .sbuHaptic(.dot, trigger: model.flight?.number)
        .task { await model.appear() }
        .onDisappear { model.disappear() }
    }

    @ViewBuilder
    private var camera: some View {
        switch model.state {
        case .running:
            CameraPreview(session: model.session, outline: outline)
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
