import CoreGraphics
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers
@testable import SbuClean

/// A folder of real photos with known copies, from the demo set of the iPhone app.
///
/// - `IMG_2001.jpg`, `IMG_2001 (1).jpg`, `IMG_2001 copia.jpg`: one file three times.
/// - `IMG_2002.jpg`, `IMG_2002 web.jpg`: a photo and its half-size copy.
/// - `IMG_2003.jpg`, `IMG_2003 (1).jpg`: one file twice.
/// - `IMG_2004.jpg` … `IMG_2007.jpg`: four other photos.
enum DemoFolder {
    final class Marker {}

    static var photos: [URL] {
        let bundle = Bundle(for: Marker.self)
        return (bundle.urls(forResourcesWithExtension: "jpg", subdirectory: "DemoPhotos") ?? []).sorted { $0.lastPathComponent < $1.lastPathComponent }
    }

    static func make(named name: String) throws -> URL {
        let folder = try TestData.folder().appending(path: name, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let photos = photos
        try #require(photos.count >= 7)
        for (index, photo) in photos.prefix(7).enumerated() {
            try FileManager.default.copyItem(at: photo, to: folder.appending(path: "IMG_200\(index + 1).jpg"))
        }
        try FileManager.default.copyItem(at: photos[0], to: folder.appending(path: "IMG_2001 (1).jpg"))
        try FileManager.default.copyItem(at: photos[0], to: folder.appending(path: "IMG_2001 copia.jpg"))
        try FileManager.default.copyItem(at: photos[2], to: folder.appending(path: "IMG_2003 (1).jpg"))

        let source = try #require(CGImageSourceCreateWithURL(photos[1] as CFURL, nil))
        let full = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
        try TestData.write(TestData.resized(full, width: full.width / 2, height: full.height / 2), to: folder.appending(path: "IMG_2002 web.jpg"), type: .jpeg)
        return folder
    }
}
