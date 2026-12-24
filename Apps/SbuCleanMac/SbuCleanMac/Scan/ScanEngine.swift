import CoreGraphics
import Foundation

/// Reads the sources and finds the pairs: once. Grouping, levels and marks come after, from the pairs.
///
/// Files of the same size are hashed; images are described in parallel on the performance cores
/// and each one is compared with those read before it, so pairs come out while the scan runs.
nonisolated struct ScanEngine: Sendable {
    /// Two prints this close are the same picture, if the pixels or the sizes say so too.
    static let sameLookDistance: Float = 0.02

    var describer: any ImageDescribing = VisionDescriber()
    var library: any PhotoLibraryReading = PhotoKitLibrary()
    /// Descriptors of earlier scans, by path, size and date; `nil` for no cache.
    var cache: AnalysisStore?
    var formats = Formats()
    var workers = ScanEngine.performanceCores

    /// The events of one scan. Ending the loop that reads them cancels the scan.
    func events(for sources: [ScanSource], control: ScanControl) -> AsyncStream<ScanEvent> {
        AsyncStream { continuation in
            let task = Task.detached(priority: .userInitiated) {
                await run(sources, control: control, continuation: continuation)
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    private func run(_ sources: [ScanSource], control: ScanControl, continuation: AsyncStream<ScanEvent>.Continuation) async {
        var seen: Set<String> = []
        var items: [PhotoItem] = []
        for source in sources {
            let found: [PhotoItem] = switch source {
            case .folder(let url, let id): FolderReader.items(in: url, sourceID: id, formats: formats)
            case .library(let id): await library.items(sourceID: id).filter { $0.kind == .image || formats.includesVideos }
            }
            // A folder inside another source is read once.
            items += found.filter { seen.insert($0.id).inserted }
        }
        continuation.yield(.listed(items))

        continuation.yield(.pairs(await contentPairs(among: items, control: control)))
        guard !Task.isCancelled else { return }

        let cached = await cache?.load() ?? [:]
        var fresh: [String: ImageAnalysis] = [:]
        var described: [(item: PhotoItem, print: [Float])] = []
        var pixelHashes: [String: Data?] = [:]
        let describer = describer
        let library = library

        await Self.forEach(items, limit: workers, control: control) { item in
            await Self.read(item, cached: cached, describer: describer, library: library)
        } then: { result in
            var pairs: [MatchPair] = []
            if let analysis = result.analysis, !analysis.featurePrint.isEmpty {
                if result.isFresh {
                    fresh[Self.cacheKey(for: result.item)] = analysis
                }
                // shortcut: every new print against all the earlier ones, about 20 s of one core at
                // 20,000 photos; index by time or by cluster when libraries of 100,000 matter.
                for other in described where other.print.count == analysis.featurePrint.count {
                    let distance = FeatureDistance.between(analysis.featurePrint, other.print)
                    guard distance <= Regrouper.maximumDistance else { continue }

                    let isExact = distance <= Self.sameLookDistance && Self.isSamePicture(result.item, other.item, hashes: &pixelHashes)
                    pairs.append(MatchPair(first: other.item.id, second: result.item.id, distance: distance, isExact: isExact))
                }
                described.append((result.item, analysis.featurePrint))
            }
            continuation.yield(.read(result.item, pairs: pairs))
        }
        await cache?.append(fresh)
    }

    // MARK: - Same content

    /// Pairs of files with the same bytes, and of library videos with the same size, frame and date.
    private func contentPairs(among items: [PhotoItem], control: ScanControl) async -> [MatchPair] {
        let files = items.filter { $0.fileURL != nil && $0.byteSize > 0 }
        let sameSize = Dictionary(grouping: files, by: \.byteSize).values.filter { $0.count > 1 }.flatMap { $0 }
        var byContent: [ContentKey: [String]] = [:]
        await Self.forEach(sameSize, limit: workers, control: control) { item in
            (item, item.fileURL.flatMap(ContentHash.sha256))
        } then: { item, hash in
            if let hash {
                byContent[ContentKey(byteSize: item.byteSize, hash: hash), default: []].append(item.id)
            }
        }

        // The library gives no file to hash: two videos of the same size, frame and date are one.
        for item in items where item.libraryIdentifier != nil && item.kind == .video && item.byteSize > 0 {
            var key = Data("\(item.pixelWidth)x\(item.pixelHeight)".utf8)
            withUnsafeBytes(of: item.captureDate?.timeIntervalSinceReferenceDate ?? 0) { key.append(contentsOf: $0) }
            byContent[ContentKey(byteSize: item.byteSize, hash: key), default: []].append(item.id)
        }

        return byContent.values.flatMap { ids in
            let sorted = ids.sorted()
            return sorted.dropFirst().map { MatchPair(first: sorted[0], second: $0, distance: 0, isExact: true) }
        }
    }

    // MARK: - One item

    private struct ReadResult: Sendable {
        var item: PhotoItem
        var analysis: ImageAnalysis?
        var isFresh = false
    }

    private struct ContentKey: Hashable {
        var byteSize: Int64
        var hash: Data
    }

    /// Fills an image's details and describes it, from the cache when the file has not changed.
    private static func read(_ item: PhotoItem, cached: [String: ImageAnalysis], describer: any ImageDescribing, library: any PhotoLibraryReading) async -> ReadResult {
        guard item.kind == .image else { return ReadResult(item: item) }

        var item = item
        if let url = item.fileURL, let details = ImageFile.details(at: url) {
            item.pixelWidth = details.pixelWidth
            item.pixelHeight = details.pixelHeight
            item.captureDate = details.captureDate ?? item.captureDate
            item.isScreenshot = !details.hasCamera && url.pathExtension.lowercased() == "png"
        }

        var result = ReadResult(item: item)
        if let analysis = cached[cacheKey(for: item)] {
            result.analysis = analysis
        } else {
            let image: CGImage? = switch item.location {
            case .file(let url): ImageFile.image(at: url, side: ImageFile.analysisSide)
            case .library(let identifier): await library.image(for: identifier, side: ImageFile.analysisSide)
            }
            result.analysis = image.flatMap(describer.analysis)
            result.isFresh = result.analysis != nil
        }
        result.item.sharpness = result.analysis?.sharpness ?? 0
        return result
    }

    /// Changes when the file does, so a changed photo is described again.
    static func cacheKey(for item: PhotoItem) -> String {
        "\(item.id)|\(item.byteSize)|\(item.modificationDate?.timeIntervalSinceReferenceDate ?? 0)"
    }

    /// Whether two pictures that look the same are the same: equal pixels for two files, equal
    /// size on disk when one is in the library, which gives no file to read.
    private static func isSamePicture(_ first: PhotoItem, _ second: PhotoItem, hashes: inout [String: Data?]) -> Bool {
        guard first.pixelCount > 0, first.pixelWidth == second.pixelWidth, first.pixelHeight == second.pixelHeight else { return false }
        guard let firstURL = first.fileURL, let secondURL = second.fileURL else {
            return first.byteSize > 0 && first.byteSize == second.byteSize
        }

        for (id, url) in [(first.id, firstURL), (second.id, secondURL)] where hashes[id] == nil {
            hashes[id] = .some(ImageFile.pixelHash(at: url))
        }
        guard let firstHash = hashes[first.id] ?? nil, let secondHash = hashes[second.id] ?? nil else { return false }

        return firstHash == secondHash
    }

    // MARK: - Parallel work

    /// Runs `work` on up to `limit` inputs at a time and hands each result to `then`, one at a
    /// time. Stops taking new inputs when the task is cancelled; waits while the scan is paused.
    private static func forEach<Input: Sendable, Output: Sendable>(
        _ inputs: [Input],
        limit: Int,
        control: ScanControl,
        work: @escaping @Sendable (Input) async -> Output,
        then: (Output) async -> Void
    ) async {
        await withTaskGroup(of: Output.self) { group in
            var remaining = inputs.makeIterator()
            var running = 0
            while true {
                while running < max(limit, 1), !Task.isCancelled, let input = remaining.next() {
                    await control.waitWhilePaused()
                    group.addTask { await work(input) }
                    running += 1
                }
                guard let output = await group.next() else { break }

                running -= 1
                await then(output)
            }
        }
    }

    /// The cores that do the heavy work; all of them on a Mac without efficiency cores.
    static var performanceCores: Int {
        var count: Int32 = 0
        var size = MemoryLayout<Int32>.size
        if sysctlbyname("hw.perflevel0.logicalcpu", &count, &size, nil, 0) == 0, count > 0 {
            return Int(count)
        }
        return ProcessInfo.processInfo.activeProcessorCount
    }
}
