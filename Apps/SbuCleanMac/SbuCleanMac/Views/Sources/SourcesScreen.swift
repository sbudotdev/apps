import SbuKit
import SwiftUI
import UniformTypeIdentifiers

/// The tool screen: the space you can free as the one figure, the places to look in, and the search.
///
/// Empty, it is one sentence and one button; a folder can also be dropped anywhere on it.
/// The full stop waits until a removal, and sets on the space that removal freed.
struct SourcesScreen: View {
    let onShowResults: () -> Void

    @Environment(CleanModel.self) private var model
    @Environment(\.openURL) private var openURL
    @State private var relocating: Source?

    /// The metadata line under the title: the app and today's date.
    private var cartiglio: String {
        String(localized: "Sbu · Clean · \(Date.now.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated)))")
    }

    var body: some View {
        @Bindable var model = model
        GeometryReader { window in
            ScrollView {
                VStack(alignment: .leading, spacing: SbuTheme.space6) {
                    SbuScreenTitle("Clean", cartiglio: cartiglio)
                    if model.sources.isEmpty {
                        SbuEmpty(sentence: "Trascina qui una cartella di foto.") {
                            Button("Aggiungi cartella") { model.isChoosingFolder = true }
                        }
                    } else {
                        figure
                            .sbuClosure($model.isClosing, word: "Liberati")
                        if let skipped = model.lastReport?.skipped, !skipped.isEmpty {
                            SkippedNote(skipped: skipped)
                        }
                        // Where to look and how, side by side: the search stays in sight.
                        HStack(alignment: .top, spacing: SbuTheme.space8) {
                            VStack(alignment: .leading, spacing: SbuTheme.space6) {
                                sources
                                search
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            MatchSettings()
                                .frame(width: SbuTheme.gridCell * 14)
                        }
                    }
                    if model.libraryAccess == .denied {
                        libraryDenied
                    }
                }
                .frame(maxWidth: SbuTheme.gridCell * 42, alignment: .leading)
                .padding(SbuTheme.space6)
                // The paper fills the window even when the content is short.
                .frame(maxWidth: .infinity, minHeight: window.size.height, alignment: .topLeading)
                // Inside the scroll, so the grid and the figure's baseline move together.
                .sbuPaper(grid: true)
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(SbuTheme.paper)
        .dropDestination(for: URL.self) { urls, _ in
            urls.forEach(model.addFolder)
            return !urls.isEmpty
        }
        .fileImporter(isPresented: $model.isChoosingFolder, allowedContentTypes: [.folder], allowsMultipleSelection: true) { result in
            for url in (try? result.get()) ?? [] {
                if let relocating {
                    model.relocate(relocating.id, to: url)
                } else {
                    model.addFolder(url)
                }
            }
            relocating = nil
        }
    }

    private var figure: some View {
        let bytes = model.showsFreed ? model.freedBytes : model.freeableBytes
        let figure = SpaceFigure(bytes: bytes)
        let context: LocalizedStringKey = model.showsFreed ? "liberati" : "da liberare"
        return SbuFigure(
            value: figure.number,
            unit: figure.figureUnit,
            fullStop: model.showsFreed ? .set : .waiting,
            context: Text(context),
            accessibilityLabel: Text("\(bytes.sizeText) \(Text(context))")
        )
    }

    private var sources: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space3) {
            SbuListCard(model.sources) { source in
                SourceRow(
                    source: source,
                    count: model.counts[source.id],
                    isMissing: model.missingSources.contains(source.id),
                    onRelocate: {
                        relocating = source
                        model.isChoosingFolder = true
                    },
                    onRemove: { model.removeSource(source.id) }
                )
            }
            HStack(spacing: SbuTheme.space3) {
                Button("Aggiungi cartella") { model.isChoosingFolder = true }
                // Denied, the sentence below says what to do: no button that would do nothing.
                if !model.hasLibrarySource, model.libraryAccess != .denied {
                    Button("Aggiungi la libreria Foto") {
                        Task { await model.addLibrary() }
                    }
                }
            }
            .disabled(model.isScanning)
        }
    }

    @ViewBuilder private var search: some View {
        if model.isScanning {
            ScanStatus()
        } else {
            VStack(alignment: .leading, spacing: SbuTheme.space3) {
                if model.phase == .done {
                    Text(model.groups.isEmpty ? "Nessun doppione trovato." : "\(model.groups.count) gruppi trovati.")
                        .font(SbuTheme.body)
                        .foregroundStyle(SbuTheme.ink)
                }
                HStack(spacing: SbuTheme.space3) {
                    if model.phase == .done, !model.groups.isEmpty {
                        SbuButton("Mostra i risultati", action: onShowResults)
                        SbuButton("Cerca di nuovo", kind: .secondary, action: model.startScan)
                    } else {
                        SbuButton("Cerca i doppioni", action: model.startScan)
                    }
                }
                .disabled(!model.canScan)
            }
        }
    }

    private var libraryDenied: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space2) {
            Text("Sbu Clean non può leggere la libreria Foto. Consentilo in Impostazioni di Sistema, Privacy e sicurezza, Foto.")
                .font(SbuTheme.body)
                .foregroundStyle(SbuTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Button("Apri Impostazioni") {
                if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Photos") {
                    openURL(url)
                }
            }
        }
    }
}

#Preview("Light") {
    SourcesScreen(onShowResults: {})
        .environment(CleanModel.preview)
        .environment(\.sbuAccent, .clean)
        .frame(width: 900, height: 640)
}

#Preview("Dark") {
    SourcesScreen(onShowResults: {})
        .environment(CleanModel.preview)
        .environment(\.sbuAccent, .clean)
        .frame(width: 900, height: 640)
        .preferredColorScheme(.dark)
}
