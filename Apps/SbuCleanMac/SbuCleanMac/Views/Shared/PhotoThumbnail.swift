import SbuKit
import SwiftUI

/// The picture of an item, fitted in its frame; a symbol for a file with no picture.
struct PhotoThumbnail: View {
    let item: PhotoItem
    /// The longer side to load, in pixels.
    var side = 400

    @Environment(ThumbnailStore.self) private var thumbnails
    @State private var image: CGImage?
    @State private var hasLoaded = false

    var body: some View {
        ZStack {
            SbuTheme.surfaceSunken
            if let image {
                Image(decorative: image, scale: 1)
                    .resizable()
                    .scaledToFit()
            } else if hasLoaded {
                Image(systemName: item.kind == .video ? "film" : "doc")
                    .font(.title2.weight(.medium))
                    .foregroundStyle(SbuTheme.inkMuted)
            }
        }
        .accessibilityHidden(true)
        .task(id: item.id) {
            image = item.kind == .other ? nil : await thumbnails.image(for: item, side: side)
            hasLoaded = true
        }
    }
}

#Preview("Light") {
    PhotoThumbnail(item: PhotoItem(id: "a", location: .file(URL(filePath: "/a.jpg")), sourceID: UUID(), name: "a.jpg", folder: "/"))
        .environment(ThumbnailStore(library: PreviewLibrary()))
        .frame(width: 168, height: 120)
        .padding()
}

#Preview("Dark") {
    PhotoThumbnail(item: PhotoItem(id: "a", location: .file(URL(filePath: "/a.jpg")), sourceID: UUID(), name: "a.jpg", folder: "/"))
        .environment(ThumbnailStore(library: PreviewLibrary()))
        .frame(width: 168, height: 120)
        .padding()
        .preferredColorScheme(.dark)
}
