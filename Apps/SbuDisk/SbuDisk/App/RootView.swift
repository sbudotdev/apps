import SbuKit
import SwiftUI

/// The one window: the opening screen, and the map pushed on it.
struct RootView: View {
    @Environment(DiskModel.self) private var model

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            DisksView()
                .navigationDestination(item: $model.map) { MapView(map: $0) }
        }
        .frame(minWidth: 780, minHeight: 540)
        .tint(SbuTheme.ink)
        .dropDestination(for: URL.self) { urls, _ in
            guard let url = urls.first else { return false }
            model.analyzeDropped(url)
            return true
        }
        .onOpenURL(perform: open)
        #if DEBUG
        .task { SandboxProbe.runPanelIfRequested() }
        #endif
    }

    private func open(_ url: URL) {
        #if DEBUG
        if SandboxProbe.runIfRequested(on: url) { return }
        #endif
        model.analyzeDropped(url)
    }
}

#Preview("Light") {
    RootView()
        .environment(DiskModel.preview())
        .environment(DiskSettings())
}

#Preview("Dark") {
    RootView()
        .environment(DiskModel.preview())
        .environment(DiskSettings())
        .preferredColorScheme(.dark)
}
