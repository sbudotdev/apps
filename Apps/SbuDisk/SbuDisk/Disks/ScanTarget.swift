import Foundation

/// One row of the opening screen: a volume, or a folder analysed in this session.
struct ScanTarget: Identifiable {
    var url: URL
    var name: String
    var volume: VolumeInfo?

    var id: URL { url }
}
