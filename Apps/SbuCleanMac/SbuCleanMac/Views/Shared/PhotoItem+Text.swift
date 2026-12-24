import Foundation

extension PhotoItem {
    /// "4032 × 3024 · 2,1 MB", or the size alone for what has no pixels.
    var measureText: String {
        guard pixelCount > 0 else { return byteSize.sizeText }

        return "\(pixelWidth.formatted(.number.grouping(.never))) × \(pixelHeight.formatted(.number.grouping(.never))) · \(byteSize.sizeText)"
    }

    /// The capture date, short, with the time: two shots of a burst differ by seconds.
    var dateText: String? {
        captureDate?.formatted(.dateTime.day().month(.abbreviated).year().hour().minute().second())
    }
}
