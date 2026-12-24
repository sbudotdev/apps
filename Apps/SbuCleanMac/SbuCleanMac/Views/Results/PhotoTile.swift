import SbuKit
import SwiftUI

/// One photo of a group: the picture, what it is, and whether it stays or goes.
///
/// A click selects it, a double click marks or unmarks it. The state is a row mark and a word,
/// never a color alone.
struct PhotoTile: View {
    let item: PhotoItem
    let isMarked: Bool
    let isLocked: Bool
    let isSelected: Bool
    let onSelect: () -> Void
    let onToggleMark: () -> Void

    /// Seven cells of the grid wide, the picture five tall.
    static let width = SbuTheme.gridCell * 7
    static let pictureHeight = SbuTheme.gridCell * 5

    private var state: LocalizedStringKey {
        isLocked ? "Bloccata" : isMarked ? "Da togliere" : "Da tenere"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space2) {
            PhotoThumbnail(item: item)
                .frame(width: Self.width, height: Self.pictureHeight)
                .clipShape(.rect(cornerRadius: SbuTheme.radiusCard))
            VStack(alignment: .leading, spacing: 0) {
                Text(item.name)
                    .font(SbuTheme.footnote.weight(.medium))
                    .foregroundStyle(SbuTheme.ink)
                    .lineLimit(1)
                    .truncationMode(.middle)
                Text(item.measureText)
                Text(item.dateText ?? "")
                if item.isCloudOnly {
                    Text("Solo in iCloud: confrontata dalla miniatura")
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .font(SbuTheme.footnote)
            .foregroundStyle(SbuTheme.inkMuted)
            .monospacedDigit()
            HStack(spacing: SbuTheme.space2) {
                if isLocked {
                    Image(systemName: "lock")
                        .font(.footnote.weight(.medium))
                        .accessibilityHidden(true)
                } else {
                    SbuRowMark(filled: isMarked)
                }
                Text(state)
                    .font(SbuTheme.footnote.weight(.medium))
            }
            .foregroundStyle(SbuTheme.ink)
        }
        .frame(width: Self.width, alignment: .leading)
        .padding(SbuTheme.space2)
        .background(isSelected ? SbuTheme.surfaceRaised : .clear, in: .rect(cornerRadius: SbuTheme.radiusCard))
        .overlay {
            RoundedRectangle(cornerRadius: SbuTheme.radiusCard)
                .strokeBorder(isSelected ? SbuTheme.ink : .clear, lineWidth: SbuTheme.checkboxStroke)
        }
        .contentShape(.rect)
        .onTapGesture(count: 2, perform: onToggleMark)
        .onTapGesture(perform: onSelect)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(item.name), \(item.measureText), \(Text(state))"))
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction(.default, onSelect)
        .accessibilityAction(named: isMarked ? "Togli il segno" : "Segna da togliere", onToggleMark)
    }
}

#Preview("Light") {
    PhotoTilePreview()
}

#Preview("Dark") {
    PhotoTilePreview()
        .preferredColorScheme(.dark)
}

private struct PhotoTilePreview: View {
    var body: some View {
        var item = PhotoItem(id: "a", location: .file(URL(filePath: "/a.jpg")), sourceID: UUID(), name: "IMG_0042 (1).jpg", folder: "/")
        item.pixelWidth = 4032
        item.pixelHeight = 3024
        item.byteSize = 2_100_000
        item.captureDate = .now
        return HStack {
            PhotoTile(item: item, isMarked: true, isLocked: false, isSelected: true, onSelect: {}, onToggleMark: {})
            PhotoTile(item: item, isMarked: false, isLocked: false, isSelected: false, onSelect: {}, onToggleMark: {})
            PhotoTile(item: item, isMarked: false, isLocked: true, isSelected: false, onSelect: {}, onToggleMark: {})
        }
        .padding()
        .environment(ThumbnailStore(library: PreviewLibrary()))
    }
}
