import CryptoKit
import Foundation
import ImageIO

/// Reads image files with ImageIO: details, a small copy to analyse, and a hash of the pixels.
nonisolated enum ImageFile {
    /// The longer side of the copy the scan analyses.
    static let analysisSide = 448

    static func details(at url: URL) -> ImageDetails? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any] else { return nil }

        var details = ImageDetails()
        let width = properties[kCGImagePropertyPixelWidth] as? Int ?? 0
        let height = properties[kCGImagePropertyPixelHeight] as? Int ?? 0
        // Orientations 5 to 8 are turned on their side: the picture is as wide as the file is tall.
        let isTurned = (properties[kCGImagePropertyOrientation] as? Int ?? 1) >= 5
        details.pixelWidth = isTurned ? height : width
        details.pixelHeight = isTurned ? width : height
        let exif = properties[kCGImagePropertyExifDictionary] as? [CFString: Any]
        if let text = exif?[kCGImagePropertyExifDateTimeOriginal] as? String {
            details.captureDate = try? Date(text, strategy: exifDate.parseStrategy)
        }
        let tiff = properties[kCGImagePropertyTIFFDictionary] as? [CFString: Any]
        details.hasCamera = tiff?[kCGImagePropertyTIFFModel] != nil || tiff?[kCGImagePropertyTIFFMake] != nil
        return details
    }

    /// The picture upright, about `side` pixels on its longer side.
    static func image(at url: URL, side: Int) -> CGImage? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }

        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: side,
        ]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }

    /// A hash of the decoded pixels: the same for two files that differ only in metadata.
    static func pixelHash(at url: URL) -> Data? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }

        let bytesPerRow = image.width * 4
        var pixels = [UInt8](repeating: 0, count: bytesPerRow * image.height)
        let drawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(
                data: buffer.baseAddress,
                width: image.width,
                height: image.height,
                bitsPerComponent: 8,
                bytesPerRow: bytesPerRow,
                space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return false }

            context.interpolationQuality = .none
            context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
            return true
        }
        return drawn ? Data(SHA256.hash(data: pixels)) : nil
    }

    /// EXIF dates have no time zone: read in the Mac's, as the camera's clock meant them.
    private static var exifDate: Date.VerbatimFormatStyle {
        Date.VerbatimFormatStyle(
            format: "\(year: .defaultDigits):\(month: .twoDigits):\(day: .twoDigits) \(hour: .twoDigits(clock: .twentyFourHour, hourCycle: .zeroBased)):\(minute: .twoDigits):\(second: .twoDigits)",
            timeZone: .current,
            calendar: Calendar(identifier: .gregorian)
        )
    }
}
