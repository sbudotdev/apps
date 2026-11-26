import CoreGraphics
import Foundation
import ImageIO

/// Loads the illustration index, making sure the catalog's prints compare with the ones this device makes.
///
/// The catalog's prints are computed on a Mac at build time. Vision pins the revision, but not that every
/// chip gives the same numbers, so the first launch prints a few thumbnails here and checks each finds
/// itself. If not, it prints every thumbnail on the device once (a minute or so, in the background) and
/// keeps the result in Application Support.
nonisolated enum PrintIndexLoader {
    @concurrent
    static func load(catalog: CardCatalog, pack: GamePack) async -> PrintIndex {
        let stored = PrintIndex(catalog.featurePrints())
        #if targetEnvironment(simulator)
        // The simulator has no real feature prints to compare: keep the catalog's.
        return stored
        #else
        if storedPrintsMatchDevice(stored, catalog: catalog, pack: pack) { return stored }
        let cache = cacheURL(catalog: catalog, pack: pack)
        if let cached = read(cache) { return cached }
        let rebuilt = PrintIndex(catalog.thumbnails().compactMap { item in
            print(of: item.data, pack: pack).map { (item.id, $0) }
        })
        write(rebuilt, to: cache)
        return rebuilt
        #endif
    }

    /// Whether a sample of thumbnails, printed here, each comes out nearest to its own stored print.
    static func storedPrintsMatchDevice(_ stored: PrintIndex, catalog: CardCatalog, pack: GamePack) -> Bool {
        let sample = catalog.thumbnails(every: 500)
        guard !sample.isEmpty else { return false }
        return sample.allSatisfy { item in
            guard let print = print(of: item.data, pack: pack) else { return false }
            return stored.nearest(to: print, count: 1).first?.id == item.id
        }
    }

    static func print(of thumbnail: Data, pack: GamePack) -> [Float]? {
        guard let source = CGImageSourceCreateWithData(thumbnail as CFData, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }
        return PrintIndex.featurePrint(of: image, region: PrintIndex.visionRegion(pack.artRegion))
    }

    private static func cacheURL(catalog: CardCatalog, pack: GamePack) -> URL {
        let version = (catalog.meta("generated_on") ?? "").filter { $0.isLetter || $0.isNumber }.prefix(64)
        return URL.applicationSupportDirectory.appending(path: "Prints/\(pack.id)-\(version).bin")
    }

    /// Format: dimension as Int32, then for each card its id length (Int32), id UTF-8, `dimension` floats.
    private static func write(_ index: PrintIndex, to url: URL) {
        var data = Data()
        func append<T>(_ value: T) { withUnsafeBytes(of: value) { data.append(contentsOf: $0) } }
        append(Int32(index.dimension))
        for (row, id) in index.ids.enumerated() {
            let utf8 = Data(id.utf8)
            append(Int32(utf8.count))
            data.append(utf8)
            index.matrix[(row * index.dimension)..<((row + 1) * index.dimension)].withUnsafeBytes { data.append(contentsOf: $0) }
        }
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? data.write(to: url, options: .atomic)
    }

    private static func read(_ url: URL) -> PrintIndex? {
        guard let data = try? Data(contentsOf: url), data.count > 4 else { return nil }
        var offset = 0
        func next<T>(_: T.Type) -> T? {
            guard offset + MemoryLayout<T>.size <= data.count else { return nil }
            defer { offset += MemoryLayout<T>.size }
            return data.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: offset, as: T.self) }
        }
        guard let dimension = next(Int32.self).map(Int.init), dimension > 0 else { return nil }
        var prints: [(id: String, print: [Float])] = []
        while offset < data.count {
            guard let length = next(Int32.self).map(Int.init), offset + length <= data.count else { return nil }
            let id = String(decoding: data[offset..<(offset + length)], as: UTF8.self)
            offset += length
            var floats: [Float] = []
            floats.reserveCapacity(dimension)
            for _ in 0..<dimension {
                guard let value = next(Float.self) else { return nil }
                floats.append(value)
            }
            prints.append((id, floats))
        }
        return PrintIndex(prints)
    }
}
