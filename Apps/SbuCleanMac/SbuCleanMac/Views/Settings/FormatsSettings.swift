import SbuKit
import SwiftUI

/// What a search reads besides photos. It counts from the next search.
struct FormatsSettings: View {
    @Environment(CleanModel.self) private var model

    var body: some View {
        @Bindable var model = model
        Form {
            Section {
                Toggle("Foto RAW", isOn: $model.formats.includesRAW)
                Toggle("Video", isOn: $model.formats.includesVideos)
                Toggle("Ogni altro file", isOn: $model.formats.includesEveryFile)
            } footer: {
                Text("I video e gli altri file sono doppi solo se identici, byte per byte. Vale dalla prossima ricerca.")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .formStyle(.grouped)
        .toggleStyle(SbuToggleStyle())
        .scrollDisabled(true)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxHeight: .infinity, alignment: .top)
    }
}

#Preview("Light") {
    FormatsSettings()
        .environment(CleanModel.preview)
        .padding()
}

#Preview("Dark") {
    FormatsSettings()
        .environment(CleanModel.preview)
        .padding()
        .preferredColorScheme(.dark)
}
