import AppKit

/// What the Mac can do with a photo outside the app.
enum PhotoActions {
    /// Shows a file in the Finder; opens Photos for a library item, which has no link to one photo.
    static func reveal(_ item: PhotoItem) {
        switch item.location {
        case .file(let url): NSWorkspace.shared.activateFileViewerSelecting([url])
        case .library: NSWorkspace.shared.open(URL(filePath: "/System/Applications/Photos.app"))
        }
    }
}
