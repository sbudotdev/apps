import SbuKit
import SwiftUI

/// The descriptors kept from earlier searches, so the next one of the same folder is fast.
struct CacheSettings: View {
    @Environment(CleanModel.self) private var model
    @State private var byteSize: Int64 = 0

    var body: some View {
        Form {
            LabeledContent("Spazio usato", value: byteSize.sizeText)
            Text("Sbu Clean ricorda come ha descritto ogni foto, non la foto. Una foto che cambia viene letta di nuovo.")
                .font(SbuTheme.footnote)
                .foregroundStyle(SbuTheme.inkMuted)
                .fixedSize(horizontal: false, vertical: true)
            Button("Svuota la cache") {
                if let cache = model.cache {
                    CacheFolder.empty(cache)
                    byteSize = CacheFolder.byteSize(of: cache)
                }
            }
            .disabled(byteSize == 0 || model.isScanning)
        }
        .task {
            byteSize = model.cache.map(CacheFolder.byteSize) ?? 0
        }
    }
}

#Preview("Light") {
    CacheSettings()
        .environment(CleanModel.preview)
        .padding()
}

#Preview("Dark") {
    CacheSettings()
        .environment(CleanModel.preview)
        .padding()
        .preferredColorScheme(.dark)
}
