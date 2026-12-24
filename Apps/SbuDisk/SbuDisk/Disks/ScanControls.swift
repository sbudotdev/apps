import SbuKit
import SwiftUI

/// What one row can do now: start, follow and cancel, or open the map.
struct ScanControls: View {
    @Environment(DiskModel.self) private var model
    let target: URL

    var body: some View {
        HStack(spacing: SbuTheme.space3) {
            switch model.scans[target] {
            case .scanning(let progress):
                Text("\(progress.items) elementi · \(model.settings.units.string(progress.size))")
                    .monospacedDigit()
                    .foregroundStyle(SbuTheme.inkMuted)
                Button("Annulla") { model.cancel(target) }
            case .done:
                Button("Analizza di nuovo") { model.analyze(target) }
                Button("Apri la mappa") { model.openMap(for: target) }
                    .buttonStyle(.borderedProminent)
            case .stopped:
                Label("L'analisi si è fermata: il volume o la cartella non c'è più.", systemImage: "exclamationmark.triangle")
                    .foregroundStyle(SbuTheme.warning)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Analizza") { model.analyze(target) }
            case nil:
                Button("Analizza") { model.analyze(target) }
            }
        }
        .font(SbuTheme.body)
    }
}

#Preview("Light") {
    ScanControls(target: FakeVolumes.startup.url)
        .environment(DiskModel.preview())
        .environment(DiskSettings())
        .padding()
}

#Preview("Dark") {
    ScanControls(target: FakeVolumes.startup.url)
        .environment(DiskModel.preview())
        .environment(DiskSettings())
        .padding()
        .preferredColorScheme(.dark)
}
