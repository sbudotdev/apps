import SbuKit
import SwiftUI

/// The score, the one figure of a screen, closed by the full stop: `.set` only when it beats the Record.
struct ScoreFigure: View {
    let score: Int
    var isRecord = false
    var context: LocalizedStringKey?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 120 pt, five grid cells: within the 72 to 144 of games (ADR-0015).
    private let size = SbuTheme.gridCell * 5

    var body: some View {
        VStack(alignment: .leading, spacing: SbuTheme.space2) {
            HStack(alignment: .lastTextBaseline, spacing: 0) {
                Text(score, format: .number)
                    .font(.sbuFigure(size: size, width: SbuTheme.figureWidthMid))
                    .monospacedDigit()
                    .foregroundStyle(SbuTheme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .contentTransition(.numericText(value: Double(score)))
                    .animation(SbuMotion.animation(SbuMotion.base, reduceMotion: reduceMotion), value: score)
                SbuFullStop(isRecord ? .set : .waiting)
            }
            if let context {
                Text(context)
                    .font(SbuTheme.body)
                    .foregroundStyle(SbuTheme.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(score) punti"))
        .accessibilityValue(context.map { Text($0) } ?? Text(verbatim: ""))
    }
}

#Preview("Light") {
    VStack(spacing: SbuTheme.space6) {
        ScoreFigure(score: 82, isRecord: true, context: "Record")
        ScoreFigure(score: 0)
    }
    .padding(SbuTheme.space4)
    .sbuPaper()
    .environment(\.sbuAccent, .rewind)
}

#Preview("Dark") {
    ScoreFigure(score: 100, isRecord: true)
        .padding(SbuTheme.space4)
        .sbuPaper()
        .environment(\.sbuAccent, .rewind)
        .preferredColorScheme(.dark)
}
