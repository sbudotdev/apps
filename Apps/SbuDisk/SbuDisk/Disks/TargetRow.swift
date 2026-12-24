import SbuKit
import SwiftUI

/// A volume or a folder with its space and, on the right, where its analysis is.
struct TargetRow: View {
    @Environment(DiskModel.self) private var model
    let target: ScanTarget

    var body: some View {
        HStack(alignment: .center, spacing: SbuTheme.space4) {
            VStack(alignment: .leading, spacing: SbuTheme.space1) {
                Text(verbatim: target.name)
                    .font(SbuTheme.headline)
                if let volume = target.volume {
                    Text("\(model.settings.units.string(volume.free)) liberi di \(model.settings.units.string(volume.capacity))")
                        .monospacedDigit()
                        .foregroundStyle(SbuTheme.inkMuted)
                    if volume.isStartup, volume.purgeable > 0 {
                        Text("macOS può liberarne altri \(model.settings.units.string(volume.purgeable)) da solo, quando servono.")
                            .font(SbuTheme.footnote)
                            .foregroundStyle(SbuTheme.inkMuted)
                    }
                    if volume.isNetwork {
                        Text("Volume di rete: l'analisi può essere lenta.")
                            .font(SbuTheme.footnote)
                            .foregroundStyle(SbuTheme.inkMuted)
                    }
                } else {
                    Text(verbatim: target.url.deletingLastPathComponent().path(percentEncoded: false))
                        .foregroundStyle(SbuTheme.inkMuted)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: SbuTheme.space2)
            ScanControls(target: target.url)
        }
        .accessibilityElement(children: .contain)
    }
}

#Preview("Light") {
    TargetRow(target: ScanTarget(url: FakeVolumes.startup.url, name: FakeVolumes.startup.name, volume: FakeVolumes.startup))
        .environment(DiskModel.preview())
        .environment(DiskSettings())
        .padding()
}

#Preview("Dark") {
    TargetRow(target: ScanTarget(url: FakeVolumes.startup.url, name: FakeVolumes.startup.name, volume: FakeVolumes.startup))
        .environment(DiskModel.preview())
        .environment(DiskSettings())
        .padding()
        .preferredColorScheme(.dark)
}
