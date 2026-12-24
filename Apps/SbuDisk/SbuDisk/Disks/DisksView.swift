import SbuKit
import SwiftUI

/// The tool screen: the free gigabytes of the startup disk, and every volume with 'Analizza'.
struct DisksView: View {
    @Environment(DiskModel.self) private var model
    @State private var viewportHeight: CGFloat = 0

    private var targets: [ScanTarget] {
        model.volumes.map { ScanTarget(url: $0.url, name: $0.name, volume: $0) }
            + model.folders.map { ScanTarget(url: $0, name: $0.lastPathComponent) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SbuTheme.space6) {
                SbuScreenTitle(verbatim: "Disk", cartiglio: Self.cartiglio(on: .now))
                FreeSpaceFigure()
                VStack(alignment: .leading, spacing: SbuTheme.space3) {
                    SbuListCard(targets) { target in
                        TargetRow(target: target)
                    }
                    Button("Analizza una cartella…", action: model.analyzeFolder)
                    Text("Puoi anche trascinare una cartella sulla finestra.")
                        .font(SbuTheme.footnote)
                        .foregroundStyle(SbuTheme.inkMuted)
                }
            }
            .padding(SbuTheme.space4)
            .frame(maxWidth: 720, alignment: .leading)
            .frame(maxWidth: .infinity, minHeight: viewportHeight, alignment: .topLeading)
            .sbuPaper()
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { viewportHeight = $0 }
        .background(SbuTheme.paper)
        .navigationTitle(Text(verbatim: "Sbu Disk"))
        .task(refreshWhileVisible)
    }

    /// Mounts and ejects arrive as notifications; free space has none, so it is read every few seconds.
    private func refreshWhileVisible() async {
        await withTaskGroup { group in
            for name in [NSWorkspace.didMountNotification, NSWorkspace.didUnmountNotification, NSWorkspace.didRenameVolumeNotification] {
                group.addTask {
                    for await _ in NSWorkspace.shared.notificationCenter.notifications(named: name).map({ _ in () }) {
                        await model.refreshVolumes()
                    }
                }
            }
            group.addTask {
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(5))
                    await model.refreshVolumes()
                }
            }
        }
    }

    /// "Sbu · Disk · gio 24 dic".
    static func cartiglio(on date: Date, locale: Locale = .current) -> String {
        "Sbu · Disk · " + date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(locale))
    }
}

#Preview("Light") {
    DisksView()
        .environment(DiskModel.preview())
        .environment(\.sbuAccent, .docs)
        .frame(width: 900, height: 640)
}

#Preview("Dark") {
    DisksView()
        .environment(DiskModel.preview())
        .environment(\.sbuAccent, .docs)
        .frame(width: 900, height: 640)
        .preferredColorScheme(.dark)
}
