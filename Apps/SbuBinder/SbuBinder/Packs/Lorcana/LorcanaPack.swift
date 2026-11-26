import CoreGraphics

extension GamePack {
    /// Disney Lorcana. The only pack, and the only place that knows Lorcana's card layout.
    static let lorcana = GamePack(
        id: "lorcana",
        name: "Disney Lorcana",
        catalogResource: "lorcana",
        cardAspectRatio: 63.0 / 88.0,
        lineRegions: [
            // "127/204 • IT • 5" under the artist, bottom left.
            LineRegion(rect: CGRect(x: 0.02, y: 0.935, width: 0.5, height: 0.065), orientation: .up),
            // Locations are printed sideways: the line runs up the right edge.
            LineRegion(rect: CGRect(x: 0.935, y: 0.62, width: 0.065, height: 0.38), orientation: .right),
        ],
        // Same window as ART_REGION in Tools/cards/build_lorcana.py: change both or neither.
        artRegion: CGRect(x: 0.04, y: 0.04, width: 0.92, height: 0.48),
        readLine: LorcanaLine.read,
        keyAlternatives: { LorcanaLine.alternatives(of: $0) },
        finishes: [
            Finish(id: "normal", label: "Normale"),
            Finish(id: "foil", label: "Foil"),
        ]
    )
}
