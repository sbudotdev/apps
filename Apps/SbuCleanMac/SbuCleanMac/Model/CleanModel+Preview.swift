#if DEBUG
import Foundation

extension CleanModel {
    /// A model for previews: nothing saved, no Photos library, no cache.
    static var preview: CleanModel {
        CleanModel(
            library: PreviewLibrary(),
            store: StateStore(directory: URL.temporaryDirectory.appending(path: "SbuCleanPreview-\(UUID().uuidString)")),
            cache: nil
        )
    }
}
#endif
