import SbuKit
import SwiftUI

/// One of the two photos face to face: the picture large, what it is under it, lock and mark.
struct ComparePane: View {
    let item: PhotoItem
    let isSelected: Bool
    @Binding var zoom: ZoomState
    let onSelect: () -> Void

    @Environment(CleanModel.self) private var model
    @State private var panStart: CGSize?
    @State private var scaleStart: CGFloat?

    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space3) {
            PhotoThumbnail(item: item, side: 2400)
                .scaleEffect(zoom.scale)
                .offset(zoom.offset)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(SbuTheme.surfaceSunken)
                .clipShape(.rect(cornerRadius: SbuTheme.radiusCard))
                .overlay {
                    RoundedRectangle(cornerRadius: SbuTheme.radiusCard)
                        .strokeBorder(isSelected ? SbuTheme.ink : SbuTheme.line, lineWidth: isSelected ? SbuTheme.checkboxStroke : SbuTheme.hairline)
                }
                .contentShape(.rect)
                .onTapGesture(perform: onSelect)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            let start = panStart ?? zoom.offset
                            panStart = start
                            zoom.pan(from: start, by: value.translation)
                        }
                        .onEnded { _ in panStart = nil }
                )
                .simultaneousGesture(
                    MagnifyGesture()
                        .onChanged { value in
                            let start = scaleStart ?? zoom.scale
                            scaleStart = start
                            zoom.setScale(start * value.magnification)
                        }
                        .onEnded { _ in scaleStart = nil }
                )
                .accessibilityElement()
                .accessibilityLabel(Text(item.name))
                .accessibilityAddTraits(isSelected ? [.isImage, .isSelected] : .isImage)

            VStack(alignment: .leading, spacing: 0) {
                Text(item.name)
                    .font(SbuTheme.headline)
                    .foregroundStyle(SbuTheme.ink)
                    .lineLimit(1)
                    .truncationMode(.middle)
                Text(item.folder)
                    .lineLimit(1)
                    .truncationMode(.head)
                Text(item.measureText)
                Text(item.dateText ?? "")
            }
            .font(SbuTheme.footnote)
            .foregroundStyle(SbuTheme.inkMuted)
            .monospacedDigit()

            HStack(spacing: SbuTheme.space5) {
                Toggle("Da togliere", isOn: marked)
                    .toggleStyle(SbuCheckboxStyle())
                    .disabled(model.isLocked(item.id))
                Toggle("Bloccata", isOn: locked)
                    .toggleStyle(SbuCheckboxStyle())
            }
            .font(SbuTheme.body)
            .foregroundStyle(SbuTheme.ink)
        }
    }

    private var marked: Binding<Bool> {
        Binding { model.marked.contains(item.id) } set: { model.setMarked($0, item.id) }
    }

    private var locked: Binding<Bool> {
        Binding { model.isLocked(item.id) } set: { model.setLocked($0, item.id) }
    }
}

#Preview("Light") {
    ComparePane(item: PhotoItem(id: "a", location: .file(URL(filePath: "/a.jpg")), sourceID: UUID(), name: "IMG_0042.jpg", folder: "/Volumes/Archivio"), isSelected: true, zoom: .constant(ZoomState()), onSelect: {})
        .environment(CleanModel.preview)
        .environment(ThumbnailStore(library: PreviewLibrary()))
        .frame(width: 420, height: 480)
        .padding()
}

#Preview("Dark") {
    ComparePane(item: PhotoItem(id: "a", location: .file(URL(filePath: "/a.jpg")), sourceID: UUID(), name: "IMG_0042.jpg", folder: "/Volumes/Archivio"), isSelected: true, zoom: .constant(ZoomState()), onSelect: {})
        .environment(CleanModel.preview)
        .environment(ThumbnailStore(library: PreviewLibrary()))
        .frame(width: 420, height: 480)
        .padding()
        .preferredColorScheme(.dark)
}
