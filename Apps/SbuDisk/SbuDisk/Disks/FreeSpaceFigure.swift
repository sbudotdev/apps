import SbuKit
import SwiftUI

/// The figure: whole gigabytes free on the startup disk. The full stop is set once something went
/// to the Trash in this session.
struct FreeSpaceFigure: View {
    @Environment(DiskModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: SbuTheme.space3) {
            SbuFigure(
                value: model.settings.units.gigabytes(model.startupVolume?.free ?? 0).formatted(),
                fullStop: model.movedToTrash > 0 ? .set : .waiting,
                context: Text("GB liberi su \(model.startupVolume?.name ?? "")")
            )
            .sbuClosure($model.showsClosure, word: "Spostati")
            if model.movedToTrash > 0 {
                Text("\(model.settings.units.string(model.movedToTrash)) nel Cestino. Svuotalo per liberarli.")
                    .font(SbuTheme.body)
                    .foregroundStyle(SbuTheme.ink)
            }
        }
    }
}

#Preview("Light") {
    FreeSpaceFigure()
        .environment(DiskModel.preview())
        .environment(DiskSettings())
        .sbuPaper(grid: true)
}

#Preview("Dark") {
    FreeSpaceFigure()
        .environment(DiskModel.preview())
        .environment(DiskSettings())
        .sbuPaper(grid: true)
        .preferredColorScheme(.dark)
}
