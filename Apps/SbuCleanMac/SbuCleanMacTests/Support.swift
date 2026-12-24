import CoreGraphics
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers
@testable import SbuClean

/// A photo for the pure tests: only what the test sets matters.
func photo(
    _ id: String,
    name: String? = nil,
    bytes: Int64 = 1000,
    width: Int = 100,
    height: Int = 100,
    date: Date? = Date(timeIntervalSinceReferenceDate: 0),
    raw: Bool = false,
    favorite: Bool = false,
    edited: Bool = false,
    screenshot: Bool = false,
    sharpness: Float = 100
) -> PhotoItem {
    var item = PhotoItem(id: id, location: .file(URL(filePath: "/photos/\(id)")), sourceID: TestData.source, name: name ?? "\(id).jpg", folder: "/photos")
    item.byteSize = bytes
    item.pixelWidth = width
    item.pixelHeight = height
    item.captureDate = date
    item.isRAW = raw
    item.isFavorite = favorite
    item.isEdited = edited
    item.isScreenshot = screenshot
    item.sharpness = sharpness
    return item
}

enum TestData {
    static let source = UUID()

    static func dictionary(_ items: [PhotoItem]) -> [String: PhotoItem] {
        Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0) })
    }

    /// A new empty folder in the temporary directory, for one test.
    static func folder() throws -> URL {
        let url = URL.temporaryDirectory.appending(path: "SbuCleanTests-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    /// A picture drawn from a seed: the same seed always draws the same picture, different seeds
    /// draw pictures far apart for the tiny descriptor.
    static func picture(seed: UInt64, width: Int = 320, height: Int = 240) -> CGImage {
        var state = seed &* 6364136223846793005 &+ 1442695040888963407
        func next() -> CGFloat {
            state = state &* 6364136223846793005 &+ 1442695040888963407
            return CGFloat(state >> 40) / CGFloat(1 << 24)
        }
        let context = CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        )!
        context.setFillColor(gray: next(), alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        for _ in 0..<12 {
            context.setFillColor(red: next(), green: next(), blue: next(), alpha: 1)
            context.fill(CGRect(x: next() * CGFloat(width), y: next() * CGFloat(height), width: next() * CGFloat(width) / 2, height: next() * CGFloat(height) / 2))
        }
        return context.makeImage()!
    }

    /// Writes a picture as PNG or JPEG, with optional metadata, and returns the file.
    @discardableResult
    static func write(_ image: CGImage, to url: URL, type: UTType = .png, properties: [CFString: Any] = [:]) throws -> URL {
        let destination = try #require(CGImageDestinationCreateWithURL(url as CFURL, type.identifier as CFString, 1, nil))
        CGImageDestinationAddImage(destination, image, properties as CFDictionary)
        #expect(CGImageDestinationFinalize(destination))
        return url
    }

    /// The same picture at another size.
    static func resized(_ image: CGImage, width: Int, height: Int) -> CGImage {
        let context = CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        )!
        context.interpolationQuality = .high
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        return context.makeImage()!
    }
}
