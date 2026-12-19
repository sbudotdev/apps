import SbuKit
import SwiftUI

/// Last step: the files, ready to share, and the cards to list by hand.
struct FilesScreen: View {
    let draft: SaleDraft
    let close: () -> Void
    @Environment(Library.self) private var library
    /// Writes the files; a parameter so a preview or a test can make it fail.
    var write: ([ExportFile]) throws -> [URL] = { try ExportFolder.write($0) }
    @State private var state = FileState.writing

    private enum FileState {
        case writing
        /// The export the files were written from, so the screen never shows another one.
        case ready(CardmarketExport, [URL])
        case failed(CardmarketExport)

        var urls: [URL] {
            if case .ready(_, let urls) = self { urls } else { [] }
        }

        var byHand: [SaleLine] {
            switch self {
            case .writing: []
            case .ready(let export, _), .failed(let export): export.byHand
            }
        }
    }

    var body: some View {
        List {
            if case .ready(let export, _) = state, !export.files.isEmpty {
                Section {
                    SbuFigure(
                        value: export.files.count.formatted(),
                        context: Text("file CSV, \(export.files.reduce(0) { $0 + $1.copies }) copie")
                    )
                    .listRowBackground(Color.clear)
                    .padding(.horizontal, SbuTheme.space4)
                    .listRowInsets(EdgeInsets())
                }
                Section {
                    ForEach(export.files) { file in
                        VStack(alignment: .leading) {
                            // Read aloud as words, found by the file's own name.
                            Text(verbatim: file.name)
                                .accessibilityLabel(Text(verbatim: file.name.replacing("-", with: " ").replacing(".csv", with: "")))
                                .accessibilityIdentifier(file.name)
                            Text("\(file.copies) copie")
                                .font(.subheadline)
                                .foregroundStyle(SbuTheme.inkMuted)
                        }
                    }
                } footer: {
                    Text("Nei file foil spunta tu la casella Foil. Prima di pubblicare, controlla sulla pagina di Cardmarket che carte e prezzi siano giusti.")
                        .foregroundStyle(SbuTheme.inkMuted)
                }
            }
            if case .failed = state {
                Section {
                    Label("Non riesco a scrivere i file. Libera spazio sull'iPhone e riprova.", systemImage: "exclamationmark.triangle")
                }
            }
            if !state.byHand.isEmpty {
                Section {
                    ForEach(state.byHand, id: \.self) { line in
                        byHand(line)
                    }
                } header: {
                    Text("Da inserire a mano")
                } footer: {
                    Text("Queste carte hanno un nome uguale o simile a quello di un'altra, o non hanno una pagina su Cardmarket: in un file finirebbero su quella sbagliata.")
                        .foregroundStyle(SbuTheme.inkMuted)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(SbuTheme.paper)
        .navigationTitle(state.urls.isEmpty ? "Esporta" : "File pronti")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Fine", action: close)
            }
        }
        .safeAreaInset(edge: .bottom) {
            switch state {
            case .ready(_, let urls) where !urls.isEmpty:
                ShareLink("Condividi i file", items: urls)
                    .buttonStyle(SbuButtonStyle(.primary))
                    .accessibilityIdentifier("shareFiles")
                    .padding(SbuTheme.space4)
                    .background(SbuTheme.paper)
            case .failed:
                Button("Riprova", action: writeFiles)
                    .buttonStyle(SbuButtonStyle(.primary))
                    .accessibilityIdentifier("retryFiles")
                    .padding(SbuTheme.space4)
                    .background(SbuTheme.paper)
            case .writing, .ready:
                EmptyView()
            }
        }
        .task { writeFiles() }
    }

    /// One state at a time, so a failure never outlives the success after it.
    private func writeFiles() {
        state = .writing
        let export = CardmarketExport(draft.lines, plainFinish: library.pack.finishes.first?.id ?? "")
        do {
            state = .ready(export, try write(export.files))
        } catch {
            state = .failed(export)
        }
    }

    @ViewBuilder
    private func byHand(_ line: SaleLine) -> some View {
        let finish = library.pack.finishes.first { $0.id == line.finish }.map { String(localized: $0.label) } ?? line.finish
        let label = VStack(alignment: .leading) {
            Text(verbatim: line.card.name)
            Text(verbatim: "\(line.quantity) × \(line.price.formatted(.currency(code: "EUR"))), \(finish), \(LanguageName.of(line.language)), \(line.condition.name)")
                .font(.subheadline)
                .foregroundStyle(SbuTheme.inkMuted)
        }
        if let url = line.card.cardmarketURL {
            Link(destination: url) { label }
                .tint(SbuTheme.ink)
                .accessibilityHint(Text("Apre la pagina su Cardmarket"))
        } else {
            label
        }
    }
}

#Preview("Light") {
    NavigationStack { FilesScreen(draft: .preview, close: {}) }
        .environment(Library())
}

#Preview("Dark") {
    NavigationStack { FilesScreen(draft: .preview, close: {}) }
        .environment(Library())
        .preferredColorScheme(.dark)
}

#Preview("Failure, light") {
    NavigationStack { FilesScreen(draft: .preview, close: {}) { _ in throw CocoaError(.fileWriteOutOfSpace) } }
        .environment(Library())
}

#Preview("Failure, dark") {
    NavigationStack { FilesScreen(draft: .preview, close: {}) { _ in throw CocoaError(.fileWriteOutOfSpace) } }
        .environment(Library())
        .preferredColorScheme(.dark)
}

private extension SaleDraft {
    @MainActor
    static var preview: SaleDraft {
        let holdings = ["1", "5"].map { Holding(copy: CopyKey(game: "lorcana", cardID: $0, language: "it", finish: "normal"), quantity: 2, price: 1) }
        return SaleDraft(holdings, prices: [:]) { Library().catalog?.saleCard(id: $0) }
    }
}
