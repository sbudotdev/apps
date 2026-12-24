// swift-tools-version: 6.0
// Throwaway sandbox spike for Sbu Snap. Not part of the SbuSnap app target.
import PackageDescription

let package = Package(
    name: "SnapSpike",
    platforms: [.macOS(.v15)],
    targets: [
        .executableTarget(name: "SnapSpike"),
        .executableTarget(name: "SpikeWindow"),
    ]
)
