import SbuKit
import SwiftUI

/// The one window: the sources first, then results, comparison and review, each a step further.
struct RootView: View {
    @Environment(CleanModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase
    @State private var path: [Route] = []

    var body: some View {
        NavigationStack(path: $path) {
            SourcesScreen { path = [.results] }
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .results: ResultsScreen(path: $path)
                    case .compare(let groupID): CompareScreen(groupID: groupID)
                    case .review: ReviewScreen { path = [] }
                    }
                }
        }
        .tint(SbuTheme.ink)
        .frame(minWidth: SbuTheme.gridCell * 36, minHeight: SbuTheme.gridCell * 24)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                model.refreshLibraryAccess()
            }
        }
        .onChange(of: model.phase) { _, phase in
            // A new search starts from the sources: the old results are gone.
            if phase == .scanning {
                path = []
            }
        }
    }
}

#Preview("Light") {
    RootView()
        .environment(CleanModel.preview)
        .environment(ThumbnailStore(library: PreviewLibrary()))
        .environment(\.sbuAccent, .clean)
}

#Preview("Dark") {
    RootView()
        .environment(CleanModel.preview)
        .environment(ThumbnailStore(library: PreviewLibrary()))
        .environment(\.sbuAccent, .clean)
        .preferredColorScheme(.dark)
}
