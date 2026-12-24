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

    /// The most pixels a picture can have to be hashed: 64 megapixels, 256 MB while it is decoded.
    static let maximumHashedPixels = 64_000_000

    /// The bytes of a picture decoded at four per pixel; `nil` for no pixels, for more than
    /// `maximumPixels`, or for sizes that do not fit.
    static func decodedByteCount(width: Int, height: Int, maximumPixels: Int = maximumHashedPixels) -> Int? {
        guard width > 0, height > 0 else { return nil }

        let (pixels, pixelsOverflow) = width.multipliedReportingOverflow(by: height)
        guard !pixelsOverflow, pixels <= maximumPixels else { return nil }

        let (bytes, bytesOverflow) = pixels.multipliedReportingOverflow(by: 4)
        return bytesOverflow ? nil : bytes
    }

    /// A hash of the decoded pixels: the same for two files that differ only in metadata.
    ///
    /// `nil` means "cannot say", and the two files are then the same only if their bytes are:
    /// a file with more than one picture (an animation, a multi-page TIFF), whose first frame
    /// says nothing about the others, and a picture too large to decode safely. The size is read
    /// from the file's properties before anything is decoded.
    static func pixelHash(at url: URL, maximumPixels: Int = maximumHashedPixels) -> Data? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil), CGImageSourceGetCount(source) == 1,
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = properties[kCGImagePropertyPixelWidth] as? Int,
              let height = properties[kCGImagePropertyPixelHeight] as? Int,
              let byteCount = decodedByteCount(width: width, height: height, maximumPixels: maximumPixels),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil),
              image.width == width, image.height == height else { return nil }

        let bytesPerRow = width * 4
        var pixels = [UInt8](repeating: 0, count: byteCount)
        let drawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(
                data: buffer.baseAddress,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: bytesPerRow,
                space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return false }

            context.interpolationQuality = .none
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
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
