import SbuKit
import SwiftData
import SwiftUI

/// The app inside the standard Sbu shell, with the not-official notice once at first launch.
struct RootView: View {
    @Environment(Library.self) private var library
    @Environment(\.modelContext) private var context
    @AppStorage("hasSeenUnofficialNotice") private var hasSeenNotice = false

    var body: some View {
        SbuAppShell("Sbu Binder", slug: "binder", accent: .binder, appIcon: Image(.appIconArtwork)) {
            BinderHome()
        } settings: {
            Section("Informazioni") {
                Text(UnofficialNotice.text)
                Text(UnofficialNotice.source)
            }
            .font(.footnote)
        }
        .alert("App non ufficiale", isPresented: .constant(!hasSeenNotice && !LaunchMode.isDemo)) {
            Button("Ho capito") { hasSeenNotice = true }
        } message: {
            Text(UnofficialNotice.text)
        }
        .task {
            // First: loading can rebuild the illustration index for a minute, and this needs only the catalog.
            CollectionStore(context: context).correctFinishes(library.finishIDs)
            await library.load()
        }
    }
}

#Preview("Light") {
    RootView()
        .modelContainer(.preview)
        .environment(Library())
}

#Preview("Dark") {
    RootView()
        .modelContainer(.preview)
        .environment(Library())
        .preferredColorScheme(.dark)
}
