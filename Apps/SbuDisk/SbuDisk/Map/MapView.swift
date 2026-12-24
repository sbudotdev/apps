import QuickLook
import SbuKit
import SwiftUI

/// The map of one scan: the path above, the sunburst and the list side by side, the collector below.
struct MapView: View {
    @Environment(DiskModel.self) private var model
    @Bindable var map: DiskMap
    @State private var showsCollector = false

    var body: some View {
        VStack(spacing: 0) {
            Breadcrumb(map: map)
            Hairline()
            if map.showsAccessNotice {
                AccessNotice()
                Hairline()
            }
            HSplitView {
                SunburstPane(map: map)
                    .frame(minWidth: 360, maxWidth: .infinity, maxHeight: .infinity)
                ItemList(map: map)
                    .frame(minWidth: 300, idealWidth: 380, maxWidth: .infinity, maxHeight: .infinity)
            }
            Hairline()
            StatusLine(map: map)
            Hairline()
            CollectorStrip(map: map, showsCollector: $showsCollector)
        }
        .background(SbuTheme.paper)
        .navigationTitle(Text(verbatim: map.current.name))
        .toolbar {
            ToolbarItem {
                if model.isAnalyzingAgain {
                    ProgressView()
                        .controlSize(.small)
                        .accessibilityLabel("Analisi in corso")
                } else {
                    Button("Analizza di nuovo", systemImage: "arrow.clockwise", action: model.analyzeAgain)
                        .help("Analizza di nuovo")
                }
            }
        }
        .quickLookPreview($map.previewURL)
        .sheet(isPresented: $showsCollector) {
            CollectorSheet(map: map)
        }
        .onChange(of: map.settings.showsHidden) { map.refresh() }
    }
}

#Preview("Light") {
    NavigationStack {
        MapView(map: .preview())
    }
    .environment(DiskModel.preview())
    .frame(width: 980, height: 660)
}

#Preview("Dark") {
    NavigationStack {
        MapView(map: .preview())
    }
    .environment(DiskModel.preview())
    .frame(width: 980, height: 660)
    .preferredColorScheme(.dark)
}
