import SbuKit
import SwiftUI

/// What the last removal left where it was, and why: nothing goes missing in silence.
struct SkippedNote: View {
    let skipped: [SkippedItem]

    var body: some View {
        DisclosureGroup {
            VStack(alignment: .leading, spacing: SbuTheme.space2) {
                ForEach(skipped) { entry in
                    VStack(alignment: .leading, spacing: 0) {
                        Text(entry.item.name)
                            .font(SbuTheme.body)
                            .foregroundStyle(SbuTheme.ink)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        Text(entry.reason.title)
                            .font(SbuTheme.footnote)
                            .foregroundStyle(SbuTheme.inkMuted)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, SbuTheme.space2)
        } label: {
            Label("\(skipped.count) elementi non tolti", systemImage: "exclamationmark.triangle")
                .font(SbuTheme.body)
                .foregroundStyle(SbuTheme.ink)
        }
    }
}

#Preview("Light") {
    SkippedNotePreview()
}

#Preview("Dark") {
    SkippedNotePreview()
        .preferredColorScheme(.dark)
}

private struct SkippedNotePreview: View {
    var body: some View {
        let item = PhotoItem(id: "a", location: .file(URL(filePath: "/a.jpg")), sourceID: UUID(), name: "IMG_0042 (1).jpg", folder: "/")
        SkippedNote(skipped: [SkippedItem(item: item, reason: .changed)])
            .padding()
            .frame(width: 420)
    }
}
