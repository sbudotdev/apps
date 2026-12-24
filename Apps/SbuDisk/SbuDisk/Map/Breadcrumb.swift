import SbuKit
import SwiftUI

/// The path from the root of the scan to the current folder: each folder before the last goes back to it.
struct Breadcrumb: View {
    let map: DiskMap
    @State private var width: CGFloat = 0

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: SbuTheme.space1) {
                ForEach(Array(map.chain.enumerated()), id: \.element.id) { level, node in
                    if level > 0 {
                        Image(systemName: "chevron.right")
                            .font(SbuTheme.footnote.weight(.medium))
                            .foregroundStyle(SbuTheme.inkMuted)
                            .accessibilityHidden(true)
                    }
                    if level < map.chain.count - 1 {
                        Button { map.go(toLevel: level) } label: { Text(verbatim: node.name) }
                            .buttonStyle(.plain)
                            .foregroundStyle(SbuTheme.inkMuted)
                    } else {
                        Text(verbatim: node.name)
                            .fontWeight(.semibold)
                            .foregroundStyle(SbuTheme.ink)
                            .accessibilityAddTraits(.isHeader)
                    }
                }
            }
            .font(SbuTheme.body)
            .lineLimit(1)
            .padding(.horizontal, SbuTheme.space4)
            .padding(.vertical, SbuTheme.space2)
            // A short path starts at the left; a long one shows its end, where you are.
            .frame(minWidth: width, alignment: .leading)
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .defaultScrollAnchor(.trailing)
        .scrollIndicators(.hidden)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Percorso")
    }
}

#Preview("Light") {
    Breadcrumb(map: .preview())
}

#Preview("Dark") {
    Breadcrumb(map: .preview())
        .preferredColorScheme(.dark)
}
