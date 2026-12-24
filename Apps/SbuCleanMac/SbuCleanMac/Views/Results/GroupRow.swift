import SbuKit
import SwiftUI

/// One group of the results: what it is, its photos side by side, and the way to compare them.
struct GroupRow: View {
    let group: MatchGroup
    @Binding var selection: String?
    let onCompare: () -> Void
    let onPreview: (PhotoItem) -> Void

    @Environment(CleanModel.self) private var model

    var body: some View {
        let members = group.members.compactMap { model.items[$0] }
        let marked = members.filter { model.marked.contains($0.id) }
        VStack(alignment: .leading, spacing: SbuTheme.space2) {
            HStack(alignment: .firstTextBaseline, spacing: SbuTheme.space3) {
                Text("\(Text(group.kind.title)) · \(members.count) elementi · \(marked.reduce(0) { $0 + $1.byteSize }.sizeText) da togliere")
                    .font(SbuTheme.subheadline.weight(.semibold))
                    .foregroundStyle(SbuTheme.ink)
                    .monospacedDigit()
                Spacer(minLength: SbuTheme.space3)
                Button("Confronta", action: onCompare)
                    .accessibilityLabel("Confronta le foto del gruppo di \(members.first?.name ?? "")")
            }
            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: SbuTheme.space2) {
                    ForEach(members) { item in
                        PhotoTile(
                            item: item,
                            isMarked: model.marked.contains(item.id),
                            isLocked: model.isLocked(item.id),
                            isSelected: selection == item.id,
                            onSelect: { selection = item.id },
                            onToggleMark: {
                                selection = item.id
                                model.toggleMark(item.id)
                            }
                        )
                        .contextMenu {
                            Button(model.marked.contains(item.id) ? "Togli il segno" : "Segna da togliere") { model.toggleMark(item.id) }
                            Button(model.isLocked(item.id) ? "Sblocca" : "Blocca") { model.setLocked(!model.isLocked(item.id), item.id) }
                            Divider()
                            Button("Confronta", action: onCompare)
                            if item.fileURL != nil {
                                Button("Anteprima") { onPreview(item) }
                                Button("Mostra nel Finder") { PhotoActions.reveal(item) }
                            } else {
                                Button("Apri Foto") { PhotoActions.reveal(item) }
                            }
                        }
                    }
                }
            }
            .scrollIndicators(.automatic)
        }
        .padding(.vertical, SbuTheme.space3)
    }
}

#Preview("Light") {
    GroupRow(group: MatchGroup(kind: .identical, members: ["a", "b"]), selection: .constant(nil), onCompare: {}, onPreview: { _ in })
        .environment(CleanModel.preview)
        .environment(ThumbnailStore(library: PreviewLibrary()))
        .padding()
}

#Preview("Dark") {
    GroupRow(group: MatchGroup(kind: .identical, members: ["a", "b"]), selection: .constant(nil), onCompare: {}, onPreview: { _ in })
        .environment(CleanModel.preview)
        .environment(ThumbnailStore(library: PreviewLibrary()))
        .padding()
        .preferredColorScheme(.dark)
}
