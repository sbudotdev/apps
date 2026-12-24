import SbuKit
import SwiftUI

/// Everything marked, by source, before it goes: the last look, and the one destructive button.
struct ReviewScreen: View {
    let onDone: () -> Void

    @Environment(CleanModel.self) private var model

    var body: some View {
        let items = model.markedItems
        let sidecars = Sidecars.leftBehind(by: items)
        VStack(alignment: .leading, spacing: 0) {
            List {
                ForEach(model.sources) { source in
                    let found = items.filter { $0.sourceID == source.id }
                    if !found.isEmpty {
                        Section {
                            ForEach(found) { item in
                                ReviewRow(item: item) { model.setMarked(false, item.id) }
                            }
                        } header: {
                            Text("\(source.name) · \(found.count) elementi · \(found.reduce(0) { $0 + $1.byteSize }.sizeText)")
                        }
                    }
                }
                if !sidecars.isEmpty {
                    Section("File .xmp che restano accanto ai RAW tolti") {
                        ForEach(sidecars, id: \.self) { url in
                            Text(url.lastPathComponent)
                                .font(SbuTheme.body)
                                .foregroundStyle(SbuTheme.inkMuted)
                        }
                    }
                }
            }
            .listStyle(.inset)
            Divider()
            HStack(alignment: .center, spacing: SbuTheme.space4) {
                VStack(alignment: .leading, spacing: SbuTheme.space1) {
                    Text("\(items.count) elementi · \(model.freeableBytes.sizeText)")
                        .font(SbuTheme.headline)
                        .foregroundStyle(SbuTheme.ink)
                        .monospacedDigit()
                    Text("I file vanno nel Cestino. Le foto della libreria restano 30 giorni in Eliminati di recente.")
                        .font(SbuTheme.footnote)
                        .foregroundStyle(SbuTheme.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: SbuTheme.space4)
                if model.isRemoving {
                    ProgressView()
                        .controlSize(.small)
                        .accessibilityLabel("Sposto nel Cestino")
                }
                SbuButton("Sposta nel Cestino", kind: .destructive, confirmationTitle: "Spostare nel Cestino \(items.count) elementi?") {
                    Task {
                        await model.removeMarked()
                        onDone()
                    }
                }
                .fixedSize()
                .disabled(items.isEmpty || model.isRemoving)
            }
            .padding(SbuTheme.space4)
        }
        .background(SbuTheme.paper)
        .navigationTitle("Rivedi e togli")
    }
}

#Preview("Light") {
    NavigationStack {
        ReviewScreen(onDone: {})
    }
    .environment(CleanModel.preview)
    .environment(ThumbnailStore(library: PreviewLibrary()))
    .frame(width: 900, height: 600)
}

#Preview("Dark") {
    NavigationStack {
        ReviewScreen(onDone: {})
    }
    .environment(CleanModel.preview)
    .environment(ThumbnailStore(library: PreviewLibrary()))
    .frame(width: 900, height: 600)
    .preferredColorScheme(.dark)
}
