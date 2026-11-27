import SbuKit
import SwiftUI

/// A card's picture from the catalog, decoded off the main actor one at a time, with the card's rounded corners.
struct CardThumbnail: View {
    let cardID: String
    var width: CGFloat = 56
    /// Read by VoiceOver when the picture stands on its own; `nil` hides it, as in rows that already name the card.
    var accessibilityName: String?
    @Environment(Library.self) private var library
    @State private var image: UIImage?

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: width * 0.05)
        ZStack {
            shape.fill(SbuTheme.surfaceSunken)
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            }
        }
        .frame(width: width, height: width / library.pack.cardAspectRatio)
        .clipShape(shape)
        .accessibilityElement()
        .accessibilityLabel(Text("Immagine della carta \(accessibilityName ?? "")"))
        .accessibilityAddTraits(.isImage)
        .accessibilityHidden(accessibilityName == nil)
        .task(id: cardID) {
            let decoder = ThumbnailDecoder.shared
            if let cached = await decoder.cached(cardID) {
                image = cached
            } else {
                image = await decoder.decode(cardID, data: library.catalog?.thumbnail(id: cardID))
            }
        }
    }
}

#Preview("Light") {
    CardThumbnail(cardID: "1", width: 120)
        .padding()
        .environment(Library())
}

#Preview("Dark") {
    CardThumbnail(cardID: "1", width: 120)
        .padding()
        .environment(Library())
        .preferredColorScheme(.dark)
}
