import SbuKit
import SwiftUI

/// What was put aside: each item can go back, and all of it can go to the Trash.
struct CollectorSheet: View {
    @Environment(DiskModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let map: DiskMap

    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space4) {
            Text("Raccolta")
                .font(SbuTheme.title2)
                .accessibilityAddTraits(.isHeader)
            if map.collector.items.isEmpty {
                Text("Non hai messo da parte nulla.")
                    .foregroundStyle(SbuTheme.inkMuted)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            } else {
                List(map.collector.items) { item in
                    CollectedRow(item: item, size: map.settings.units.string(item.size)) { map.putBack(item.id) }
                }
                .listStyle(.inset)
                .clipShape(.rect(cornerRadius: SbuTheme.radiusCard))
                .overlay {
                    RoundedRectangle(cornerRadius: SbuTheme.radiusCard).strokeBorder(SbuTheme.line, lineWidth: SbuTheme.hairline)
                }
                if let report = model.lastReport, report.missingCount > 0 {
                    Text("\(report.missingCount) elementi non c'erano più: li ho saltati.")
                        .font(SbuTheme.footnote)
                        .foregroundStyle(SbuTheme.inkMuted)
                }
                LabeledContent("Totale") {
                    Text(verbatim: map.settings.units.string(map.collector.totalSize))
                        .monospacedDigit()
                }
                .font(SbuTheme.headline)
            }
            HStack(spacing: SbuTheme.space3) {
                SbuButton("Chiudi", kind: .secondary) { dismiss() }
                if !map.collector.items.isEmpty {
                    SbuButton("Sposta nel Cestino", kind: .destructive, confirmationTitle: CollectorStrip.question(for: map)) {
                        Task { await model.moveToTrash() }
                    }
                    .disabled(map.isTrashing)
                }
            }
        }
        .padding(SbuTheme.space5)
        .frame(width: 600, height: 480)
        .background(SbuTheme.paper)
    }
}

#Preview("Light") {
    CollectorSheet(map: .preview(collected: true))
        .environment(DiskModel.preview())
}

#Preview("Dark") {
    CollectorSheet(map: .preview(collected: true))
        .environment(DiskModel.preview())
        .preferredColorScheme(.dark)
}
