// Vision feature prints for Sbu Binder's catalog, run by build_lorcana.py on macOS.
//
// Usage: swift featureprints.swift <images-dir> <out-dir> <x> <y> <w> <h>
//   x y w h  the art window, normalized with the origin at the top left (as in LorcanaPack.artRegion)
//
// Writes <out-dir>/<name>.bin with the raw float32 elements of a revision 2 print, skipping files already there.
// The app compares a camera frame with these, so the revision must match CardIdentifier's: both pin revision 2.
import Foundation
import Vision

let arguments = CommandLine.arguments
guard arguments.count == 7, let x = Double(arguments[3]), let y = Double(arguments[4]),
      let w = Double(arguments[5]), let h = Double(arguments[6]) else {
    FileHandle.standardError.write(Data("usage: swift featureprints.swift <images-dir> <out-dir> <x> <y> <w> <h>\n".utf8))
    exit(64)
}
let source = URL(fileURLWithPath: arguments[1])
let target = URL(fileURLWithPath: arguments[2])
// Vision's region of interest has its origin at the bottom left.
let region = CGRect(x: x, y: 1 - y - h, width: w, height: h)

let images = try FileManager.default.contentsOfDirectory(at: source, includingPropertiesForKeys: nil)
    .filter { $0.pathExtension == "jpg" }
    .filter { !FileManager.default.fileExists(atPath: target.appendingPathComponent($0.deletingPathExtension().lastPathComponent + ".bin").path) }

let failures = Failures()
DispatchQueue.concurrentPerform(iterations: images.count) { index in
    let image = images[index]
    let request = VNGenerateImageFeaturePrintRequest()
    request.revision = VNGenerateImageFeaturePrintRequestRevision2
    request.imageCropAndScaleOption = .scaleFill
    request.regionOfInterest = region
    do {
        try VNImageRequestHandler(url: image).perform([request])
        guard let print = request.results?.first, print.elementType == .float else { throw CocoaError(.featureUnsupported) }
        let out = target.appendingPathComponent(image.deletingPathExtension().lastPathComponent + ".bin")
        try print.data.write(to: out)
    } catch {
        failures.add("\(image.lastPathComponent): \(error)")
    }
}
print("feature prints: \(images.count - failures.count) new")
if failures.count > 0 {
    FileHandle.standardError.write(Data(failures.all.joined(separator: "\n").utf8))
    exit(1)
}

final class Failures: @unchecked Sendable {
    private let lock = NSLock()
    private var items: [String] = []
    func add(_ item: String) { lock.withLock { items.append(item) } }
    var count: Int { lock.withLock { items.count } }
    var all: [String] { lock.withLock { items } }
}
