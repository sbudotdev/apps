import SbuKit
import SwiftUI

/// One marked item in the review: small picture, name, where it is, size, and the way to keep it.
struct ReviewRow: View {
    let item: PhotoItem
    let onKeep: () -> Void

    var body: some View {
        HStack(spacing: SbuTheme.space3) {
            PhotoThumbnail(item: item, side: 160)
                .frame(width: SbuTheme.gridCell * 2, height: SbuTheme.gridCell * 2)
                .clipShape(.rect(cornerRadius: SbuTheme.radiusControl))
            VStack(alignment: .leading, spacing: 0) {
                Text(item.name)
                    .font(SbuTheme.body)
                    .foregroundStyle(SbuTheme.ink)
                    .lineLimit(1)
                    .truncationMode(.middle)
                Text(item.folder)
                    .font(SbuTheme.footnote)
                    .foregroundStyle(SbuTheme.inkMuted)
                    .lineLimit(1)
                    .truncationMode(.head)
            }
            Spacer(minLength: SbuTheme.space3)
            Text(item.byteSize.sizeText)
                .font(SbuTheme.body)
                .foregroundStyle(SbuTheme.inkMuted)
                .monospacedDigit()
            Button("Tieni", action: onKeep)
                .accessibilityLabel("Tieni \(item.name)")
        }
    }
}

#Preview("Light") {
    ReviewRowPreview()
}

#Preview("Dark") {
    ReviewRowPreview()
        .preferredColorScheme(.dark)
}

private struct ReviewRowPreview: View {
    var body: some View {
        var item = PhotoItem(id: "a", location: .file(URL(filePath: "/Volumes/Archivio/a.jpg")), sourceID: UUID(), name: "IMG_0042 (1).jpg", folder: "/Volumes/Archivio/Foto/Vacanze")
        item.byteSize = 2_100_000
        return ReviewRow(item: item, onKeep: {})
            .padding()
            .frame(width: 520)
            .environment(ThumbnailStore(library: PreviewLibrary()))
    }
}
