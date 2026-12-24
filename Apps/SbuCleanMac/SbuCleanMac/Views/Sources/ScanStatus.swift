import SbuKit
import SwiftUI

/// The search while it runs, in place of its button: how far it is, what it found, pause and cancel.
struct ScanStatus: View {
    @Environment(CleanModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space3) {
            ProgressView(value: Double(model.readCount), total: Double(max(model.totalCount, 1))) {
                Text(model.phase == .paused ? "In pausa" : "Cerco i doppioni")
                    .font(SbuTheme.headline)
                    .foregroundStyle(SbuTheme.ink)
            } currentValueLabel: {
                Text("Letti \(model.readCount) di \(model.totalCount) · gruppi trovati: \(model.groups.count)")
                    .font(SbuTheme.footnote)
                    .foregroundStyle(SbuTheme.inkMuted)
                    .monospacedDigit()
            }
            .tint(SbuTheme.ink)
            HStack(spacing: SbuTheme.space3) {
                if model.phase == .paused {
                    Button("Riprendi", action: model.resumeScan)
                } else {
                    Button("Pausa", action: model.pauseScan)
                }
                Button("Annulla", action: model.cancelScan)
            }
        }
    }
}

#Preview("Light") {
    ScanStatus()
        .environment(CleanModel.preview)
        .padding()
        .frame(width: 480)
}

#Preview("Dark") {
    ScanStatus()
        .environment(CleanModel.preview)
        .padding()
        .frame(width: 480)
        .preferredColorScheme(.dark)
}
