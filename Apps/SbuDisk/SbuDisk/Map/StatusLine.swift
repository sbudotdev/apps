import SbuKit
import SwiftUI

/// The name and size of what is under the pointer; with nothing pointed, of what is selected.
struct StatusLine: View {
    let map: DiskMap

    private var subject: (name: String, size: Int64)? {
        if let index = map.hoveredSegment, map.segments.indices.contains(index) {
            let segment = map.segments[index]
            if case .smaller(let count) = segment.content {
                return (String(localized: "\(count) elementi più piccoli"), segment.size)
            }
            return (segment.name, segment.size)
        }
        if let node = map.items.first(where: { $0.id == map.selection }) {
            return (node.name, map.size(of: node))
        }
        return nil
    }

    var body: some View {
        HStack(spacing: SbuTheme.space2) {
            if let subject {
                Text(verbatim: subject.name)
                    .lineLimit(1)
                    .truncationMode(.middle)
                Text(verbatim: map.settings.units.string(subject.size))
                    .monospacedDigit()
                    .foregroundStyle(SbuTheme.inkMuted)
            } else {
                Text("Punta un segmento per vederne nome e dimensione. Un clic lo apre, un clic al centro torna indietro.")
                    .foregroundStyle(SbuTheme.inkMuted)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .font(SbuTheme.footnote)
        .foregroundStyle(SbuTheme.ink)
        .padding(.horizontal, SbuTheme.space4)
        .padding(.vertical, SbuTheme.space2)
        .accessibilityElement(children: .combine)
    }
}

#Preview("Light") {
    StatusLine(map: .preview())
        .environment(DiskModel.preview())
        .environment(DiskSettings())
}

#Preview("Dark") {
    StatusLine(map: .preview())
        .environment(DiskModel.preview())
        .environment(DiskSettings())
        .preferredColorScheme(.dark)
}
