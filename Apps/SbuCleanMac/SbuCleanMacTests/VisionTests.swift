import Foundation
import ImageIO
import UniformTypeIdentifiers
import Testing
@testable import SbuClean

/// The real pipeline on real photos: Vision feature prints, on this Mac.
@MainActor
struct VisionTests {
    @Test func realPhotosGroupAsExpectedAtTheDefaultLevel() async throws {
        let folder = try DemoFolder.make(named: "Foto")
        let model = CleanModel(
            library: FakeLibrary(), describer: VisionDescriber(), trash: FakeTrash(folder: try TestData.folder()),
            bookmarks: FakeBookmarks(), store: StateStore(directory: try TestData.folder()), cache: nil
        )
        model.addFolder(folder)
        await model.scan()

        let groups = Set(model.groups.map { Set($0.members.map { ($0 as NSString).lastPathComponent }) })
        #expect(groups == [
            ["IMG_2001.jpg", "IMG_2001 (1).jpg", "IMG_2001 copia.jpg"],
            ["IMG_2002.jpg", "IMG_2002 web.jpg"],
            ["IMG_2003.jpg", "IMG_2003 (1).jpg"],
        ])
        #expect(model.groups.map(\.kind) == [.identical, .identical, .similar])
        // The copies by name and the smaller one go; the three originals stay.
        let marked = Set(model.marked.map { ($0 as NSString).lastPathComponent })
        #expect(marked == ["IMG_2001 (1).jpg", "IMG_2001 copia.jpg", "IMG_2002 web.jpg", "IMG_2003 (1).jpg"])

        model.level = 0
        #expect(model.groups.count == 2)
        #expect(model.groups.allSatisfy { $0.kind == .identical })
    }
}

/// The distances the level slider is built on, measured again on the demo photos.
struct ThresholdTests {
    @Test func copiesFallInsideTheDefaultLevelAndDifferentPhotosOutsideTheWidest() throws {
        let folder = try TestData.folder()
        func print(of image: CGImage, quality: Double) throws -> [Float] {
            let url = try TestData.write(image, to: folder.appending(path: "p.jpg"), type: .jpeg, properties: [kCGImageDestinationLossyCompressionQuality: quality])
            let small = try #require(ImageFile.image(at: url, side: ImageFile.analysisSide))
            return try #require(ImageAnalyzer.visionAnalysis(of: small)).featurePrint
        }
        let defaultDistance = Regrouper.distance(atLevel: Regrouper.defaultLevel)
        var originals: [[Float]] = []
        for photo in DemoFolder.photos {
            let source = try #require(CGImageSourceCreateWithURL(photo as CFURL, nil))
            let full = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
            let original = try print(of: full, quality: 0.95)
            let savedAgain = try print(of: full, quality: 0.5)
            #expect(FeatureDistance.between(original, savedAgain) <= defaultDistance, "\(photo.lastPathComponent)")
            originals.append(original)
        }
        try #require(originals.count > 50)
        for first in originals.indices {
            for second in (first + 1)..<originals.count {
                #expect(FeatureDistance.between(originals[first], originals[second]) > Regrouper.maximumDistance)
            }
        }
    }
}
