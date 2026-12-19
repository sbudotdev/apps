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
            LineRegion(rect: CGRect(x: 0.01, y: 0.915, width: 0.55, height: 0.085), orientation: .up),
            // Locations are printed sideways: the line runs up the right edge.
            LineRegion(rect: CGRect(x: 0.915, y: 0.6, width: 0.085, height: 0.4), orientation: .right),
        ],
        // Same window as ART_REGION in Tools/cards/build_lorcana.py: change both or neither.
        artRegion: CGRect(x: 0.04, y: 0.04, width: 0.92, height: 0.48),
        readLine: LorcanaLine.read,
        keyAlternatives: { LorcanaLine.alternatives(of: $0) },
        languages: ["it", "en", "fr", "de", "ja", "zh"],
        finishes: [
            Finish(id: "normal", label: "Normale"),
            Finish(id: "foil", label: "Foil"),
        ]
    )
}
