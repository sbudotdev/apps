import SbuKit
import SwiftUI

/// One source in the list: its name, where it is, what the last search found in it, and the way out.
struct SourceRow: View {
    let source: Source
    /// Items found in the last search; `nil` before one.
    let count: Int?
    let isMissing: Bool
    let onRelocate: () -> Void
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: SbuTheme.space3) {
            Image(systemName: source.kind == .photosLibrary ? "photo.on.rectangle" : "folder")
                .fontWeight(.medium)
                .foregroundStyle(SbuTheme.ink)
                .frame(width: SbuTheme.space6)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: SbuTheme.space1) {
                Text(source.name)
                    .font(SbuTheme.body)
                    .foregroundStyle(SbuTheme.ink)
                    .lineLimit(1)
                if !source.path.isEmpty {
                    Text(source.path)
                        .font(SbuTheme.footnote)
                        .foregroundStyle(SbuTheme.inkMuted)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
            }
            Spacer(minLength: SbuTheme.space3)
            if isMissing {
                Label("Non trovata", systemImage: "exclamationmark.triangle")
                    .font(SbuTheme.footnote)
                    .foregroundStyle(SbuTheme.danger)
                Button("Scegli di nuovo", action: onRelocate)
            } else if let count {
                Text("\(count) elementi")
                    .font(SbuTheme.footnote)
                    .foregroundStyle(SbuTheme.inkMuted)
                    .monospacedDigit()
            }
            Button("Togli", systemImage: "xmark", action: onRemove)
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .help("Togli dall'elenco")
                .accessibilityLabel("Togli \(source.name) dall'elenco")
        }
    }
}

#Preview("Light") {
    SourceRowPreview()
}

#Preview("Dark") {
    SourceRowPreview()
        .preferredColorScheme(.dark)
}

private struct SourceRowPreview: View {
    var body: some View {
        VStack {
            SourceRow(source: Source(kind: .folder, name: "Vacanze 2024", path: "/Volumes/Archivio/Foto/Vacanze 2024"), count: 1240, isMissing: false, onRelocate: {}, onRemove: {})
            SourceRow(source: Source(kind: .folder, name: "Disco esterno", path: "/Volumes/Esterno"), count: nil, isMissing: true, onRelocate: {}, onRemove: {})
            SourceRow(source: Source(kind: .photosLibrary, name: "Libreria Foto", path: ""), count: nil, isMissing: false, onRelocate: {}, onRemove: {})
        }
        .padding()
        .frame(width: 560)
    }
}
