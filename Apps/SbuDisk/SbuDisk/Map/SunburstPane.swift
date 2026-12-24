import SbuKit
import SwiftUI

/// The left side of the map: the sunburst, or the empty state when the folder holds nothing.
struct SunburstPane: View {
    let map: DiskMap

    var body: some View {
        if map.segments.isEmpty {
            SbuEmpty(sentence: "Qui non c'è nulla che occupi spazio.") {
                if map.chain.count > 1 {
                    Button("Torna alla cartella superiore", action: map.goUp)
                }
            }
            .padding(SbuTheme.space4)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .sbuPaper()
        } else {
            SunburstView(map: map)
                .padding(SbuTheme.space4)
        }
    }
}

#Preview("Light") {
    SunburstPane(map: .preview())
        .environment(DiskModel.preview())
        .environment(DiskSettings())
}

#Preview("Dark") {
    SunburstPane(map: .preview())
        .environment(DiskModel.preview())
        .environment(DiskSettings())
        .preferredColorScheme(.dark)
}
