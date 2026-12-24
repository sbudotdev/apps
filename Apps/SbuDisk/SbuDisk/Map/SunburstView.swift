import SbuKit
import SwiftUI

/// The sunburst, drawn in ink only: each ring lighter than the one inside, a paper line between
/// segments, the selected and the pointed segment in full ink. For VoiceOver it is one element that
/// sends to the list, where everything it shows has a name.
struct SunburstView: View {
    let map: DiskMap
    @State private var size: CGSize = .zero

    /// Ink opacity of rings 1 to 5.
    // shortcut: the design tokens have no opacity scale yet; move these to Design/tokens.json when they do.
    private static let ringOpacity: [Double] = [0.78, 0.6, 0.45, 0.32, 0.22]
    /// Arcs that are not one item: smaller items gathered, space that cannot be read.
    private static let faintOpacity = 0.12
    /// Points of arc under which a segment gets no paper line around it.
    private static let minStrokedArc: CGFloat = 4

    /// One arc ready to draw.
    private struct Shape {
        let path: Path
        let opacity: Double
        let isThin: Bool
    }

    private var geometry: SunburstGeometry {
        // Only the rings that hold something: a shallow folder fills the pane too.
        SunburstGeometry(radius: min(size.width, size.height) / 2, depth: map.segments.reduce(1) { max($0, $1.level) })
    }

    var body: some View {
        let segments = map.segments
        let hovered = map.hoveredSegment
        let selection = map.selection
        let geometry = geometry
        Canvas { context, size in
            let centre = CGPoint(x: size.width / 2, y: size.height / 2)
            let shapes = segments.enumerated().map { index, segment in
                let ring = geometry.ring(segment.level)
                return Shape(
                    path: Self.sector(centre: centre, inner: ring.inner, outer: ring.outer, from: segment.start, to: segment.end),
                    opacity: index == hovered || (segment.level == 1 && segment.nodeID == selection && selection != nil) ? 1 : Self.opacity(of: segment),
                    isThin: (segment.end - segment.start) * 2 * .pi * ring.inner < Self.minStrokedArc
                )
            }
            // One layer per tone, filled solid and then faded as a whole: thin arcs side by side
            // (a folder of four hundred photos) make one even ring, with no seams and no moiré.
            for opacity in Set(shapes.map(\.opacity)) {
                var tone = context
                tone.opacity = opacity
                tone.drawLayer { layer in
                    for shape in shapes where shape.opacity == opacity {
                        layer.fill(shape.path, with: .color(SbuTheme.ink), style: FillStyle(antialiased: !shape.isThin))
                    }
                }
            }
            for shape in shapes where !shape.isThin {
                context.stroke(shape.path, with: .color(SbuTheme.paper), lineWidth: SbuTheme.hairline)
            }
        }
        .overlay {
            CentreLabel(name: map.current.name, size: map.settings.units.string(map.currentSize), canGoUp: map.chain.count > 1)
                .frame(width: geometry.centreRadius * 1.7, height: geometry.centreRadius * 1.7)
                .allowsHitTesting(false)
        }
        .onGeometryChange(for: CGSize.self) { $0.size } action: { size = $0 }
        .contentShape(.rect)
        .onContinuousHover { phase in
            switch phase {
            case .active(let location): map.hoveredSegment = segment(at: location)
            case .ended: map.hoveredSegment = nil
            }
        }
        .onTapGesture { location in tap(at: location) }
        .onDrag(dragItem)
        .accessibilityElement()
        .accessibilityAddTraits(.isImage)
        .accessibilityLabel("Mappa di \(map.current.name)")
        .accessibilityValue(summary)
        .accessibilityHint("I contenuti sono nell'elenco accanto, dal più grande.")
    }

    /// The three largest items, for VoiceOver.
    private var summary: Text {
        let largest = map.items.prefix(3).map { "\($0.name), \(map.settings.units.string(map.size(of: $0)))" }
        return Text(verbatim: largest.formatted(.list(type: .and)))
    }

    private func segment(at location: CGPoint) -> Int? {
        let offset = CGSize(width: location.x - size.width / 2, height: location.y - size.height / 2)
        guard let level = geometry.level(at: offset), level > 0 else { return nil }
        return SunburstLayout.index(in: map.segments, level: level, turn: SunburstGeometry.turn(at: offset))
    }

    private func tap(at location: CGPoint) {
        let offset = CGSize(width: location.x - size.width / 2, height: location.y - size.height / 2)
        if geometry.level(at: offset) == 0 {
            map.goUp()
        } else if let index = segment(at: location) {
            // A gathered arc opens its folder, where the list names every small item.
            map.enter(SunburstLayout.path(to: index, in: map.segments))
        }
    }

    /// Dragging a segment to the collector carries its path under the current folder.
    private func dragItem() -> NSItemProvider {
        let path = map.hoveredSegment.flatMap { index in
            map.segments[index].nodeID == nil ? nil : SunburstLayout.path(to: index, in: map.segments)
        } ?? []
        return NSItemProvider(object: CollectorStrip.payload(for: path) as NSString)
    }

    private static func opacity(of segment: SunburstSegment) -> Double {
        if segment.nodeID == nil || segment.kind == .hiddenSpace || segment.kind == .unreadable { return faintOpacity }
        return ringOpacity[min(segment.level, ringOpacity.count) - 1]
    }

    private static func sector(centre: CGPoint, inner: CGFloat, outer: CGFloat, from start: Double, to end: Double) -> Path {
        // Turns clockwise from twelve o'clock, in a space whose y grows downward.
        let from = Angle.degrees(start * 360 - 90)
        let to = Angle.degrees(end * 360 - 90)
        var path = Path()
        path.addArc(center: centre, radius: outer, startAngle: from, endAngle: to, clockwise: false)
        path.addArc(center: centre, radius: inner, startAngle: to, endAngle: from, clockwise: true)
        path.closeSubpath()
        return path
    }
}

#Preview("Light") {
    SunburstView(map: .preview())
        .environment(DiskModel.preview())
        .environment(DiskSettings())
        .padding()
}

#Preview("Dark") {
    SunburstView(map: .preview())
        .environment(DiskModel.preview())
        .environment(DiskSettings())
        .padding()
        .preferredColorScheme(.dark)
}
