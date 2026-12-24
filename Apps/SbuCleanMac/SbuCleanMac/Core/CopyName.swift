import Foundation

/// Tells a file name that says "I am a copy": `foto (1).jpg`, `foto copia.jpg`, `foto copy 2.jpg`.
nonisolated enum CopyName {
    /// Whether the name, extension included, ends like a copy made by the Finder, a browser or a chat app.
    static func looksLikeCopy(_ name: String) -> Bool {
        let stem = (name as NSString).deletingPathExtension
        return stem.contains(/(?i)(\(\d+\)|[ _-](copia|copy)( \d+)?)$/)
    }
}
