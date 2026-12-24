import QuickLook
import SbuKit
import SwiftUI

/// The results: the groups on one side, the rules that mark them on the other.
///
/// A management screen: plain paper, no grid under the photos.
struct ResultsScreen: View {
    @Binding var path: [Route]

    @Environment(CleanModel.self) private var model
    @State private var kind: MatchKind?
    @State private var selection: String?
    @State private var previewURL: URL?

    private var selected: PhotoItem? {
        selection.flatMap { model.items[$0] }
    }

    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                header
                Divider()
                groups
                if let refusal = model.refusal {
                    Divider()
                    Label(refusal == .locked ? "Questa foto è bloccata: sbloccala per segnarla." : "Una foto del gruppo resta sempre: togli prima il segno a un'altra.", systemImage: "info.circle")
                        .font(SbuTheme.footnote)
                        .foregroundStyle(SbuTheme.ink)
                        .padding(SbuTheme.space3)
                }
            }
            .frame(minWidth: SbuTheme.gridCell * 18, maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            Divider()
            RulesPanel()
                .frame(width: SbuTheme.gridCell * 12)
        }
        .background(SbuTheme.paper)
        .navigationTitle("Risultati")
        .quickLookPreview($previewURL)
        .toolbar {
            ToolbarItemGroup {
                Button("Segna in automatico", systemImage: "wand.and.stars", action: model.markAutomatically)
                    .help("Segna in ogni gruppo tutto tranne la foto che le regole tengono")
                Button("Togli i segni", systemImage: "square.dashed", action: model.clearMarks)
                    .disabled(model.marked.isEmpty)
            }
            ToolbarItemGroup {
                Button("Segna o togli il segno", systemImage: "checkmark.square") {
                    if let selection {
                        model.toggleMark(selection)
                    }
                }
                .keyboardShortcut(.return, modifiers: [])
                .disabled(selection == nil)
                Button(selection.map(model.isLocked) == true ? "Sblocca" : "Blocca", systemImage: "lock") {
                    if let selection {
                        model.setLocked(!model.isLocked(selection), selection)
                    }
                }
                .keyboardShortcut("l", modifiers: .command)
                .disabled(selection == nil)
                Button("Anteprima", systemImage: "eye") {
                    previewURL = selected?.fileURL
                }
                .keyboardShortcut(.space, modifiers: [])
                .disabled(selected?.fileURL == nil)
            }
            ToolbarItem(placement: .primaryAction) {
                Button("Rivedi") { path.append(.review) }
                    .disabled(model.marked.isEmpty)
                    .help("Rivedi quello che è segnato prima di toglierlo")
            }
        }
        .labelStyle(.titleAndIcon)
    }

    private var header: some View {
        HStack(spacing: SbuTheme.space4) {
            Picker("Mostra", selection: $kind) {
                Text("Tutte").tag(MatchKind?.none)
                ForEach(MatchKind.allCases, id: \.self) { kind in
                    Text(kind.title).tag(MatchKind?.some(kind))
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .fixedSize()
            Spacer(minLength: SbuTheme.space3)
            Text("\(model.marked.count) segnate · \(model.freeableBytes.sizeText)")
                .font(SbuTheme.subheadline)
                .foregroundStyle(SbuTheme.inkMuted)
                .monospacedDigit()
        }
        .padding(SbuTheme.space3)
    }

    @ViewBuilder private var groups: some View {
        let shown = model.groups(of: kind)
        if shown.isEmpty {
            Text(model.groups.isEmpty ? "Nessun gruppo a questo livello. Sposta il cursore verso Simili." : "Nessun gruppo di questo tipo.")
                .font(SbuTheme.body)
                .foregroundStyle(SbuTheme.inkMuted)
                .padding(SbuTheme.space4)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        } else {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(shown) { group in
                        GroupRow(group: group, selection: $selection, onCompare: { path.append(.compare(group.id)) }, onPreview: { previewURL = $0.fileURL })
                        Divider()
                    }
                }
                .padding(.horizontal, SbuTheme.space3)
            }
        }
    }
}

#Preview("Light") {
    NavigationStack {
        ResultsScreen(path: .constant([]))
    }
    .environment(CleanModel.preview)
    .environment(ThumbnailStore(library: PreviewLibrary()))
    .frame(width: 980, height: 640)
}

#Preview("Dark") {
    NavigationStack {
        ResultsScreen(path: .constant([]))
    }
    .environment(CleanModel.preview)
    .environment(ThumbnailStore(library: PreviewLibrary()))
    .frame(width: 980, height: 640)
    .preferredColorScheme(.dark)
}
