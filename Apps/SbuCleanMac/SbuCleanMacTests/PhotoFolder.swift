import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers
@testable import SbuClean

/// A folder of generated photos with known copies, for the scan and model tests.
///
/// - `p1.png`, `p1 (1).png`: the same file twice.
/// - `p1-meta.png`: the same pixels, saved with other metadata.
/// - `p1-small.jpg`: the same picture, smaller and as JPEG.
/// - `p2.png`, `p3.png`: other pictures.
/// - `v1.mov`, `v2.mov`: the same bytes; `v3.mov`: other bytes of the same length.
struct PhotoFolder {
    let url: URL

    init() throws {
        url = try TestData.folder()
        let first = TestData.picture(seed: 1)
        try TestData.write(first, to: file("p1.png"))
        try FileManager.default.copyItem(at: file("p1.png"), to: file("p1 (1).png"))
        try TestData.write(first, to: file("p1-meta.png"), properties: [kCGImagePropertyPNGDictionary: [kCGImagePropertyPNGDescription: "saved again"]])
        try TestData.write(TestData.resized(first, width: 160, height: 120), to: file("p1-small.jpg"), type: .jpeg)
        try TestData.write(TestData.picture(seed: 2), to: file("p2.png"))
        try TestData.write(TestData.picture(seed: 3), to: file("p3.png"))
        try Data(repeating: 1, count: 4096).write(to: file("v1.mov"))
        try Data(repeating: 1, count: 4096).write(to: file("v2.mov"))
        try Data(repeating: 2, count: 4096).write(to: file("v3.mov"))
    }

    func file(_ name: String) -> URL {
        url.appending(path: name)
    }

    /// The item identifier of a file of the folder, as the scan names it.
    func id(_ name: String) -> String {
        // The enumerator resolves /var to /private/var: ask it, do not guess.
        FolderReader.items(in: url, sourceID: TestData.source, formats: Formats(includesEveryFile: true)).first { $0.name == name }?.id ?? name
    }

    func ids(_ names: String...) -> Set<String> {
        Set(names.map(id))
    }
}
